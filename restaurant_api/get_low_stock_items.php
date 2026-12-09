<?php

header("Content-Type: application/json");

require_once "db.php";
require_once "auth.php";
require_once "stock_unit.php";
$authUser = requireAuth(["Chef", "Admin"]);

$restaurantId = $authUser["restaurantId"];

/*
|--------------------------------------------------------------------------
| Low Stock Items (computed, not manually flagged)
|--------------------------------------------------------------------------
|
| Separate from the chef's manual "Unavailable Items" list - this finds
| finished-goods items that are still marked available but whose recipe
| (subitems) needs more of some raw material than currentStock has left
| for even one more unit. Since a low stock count is often just a stale
| entry (nobody logged a delivery yet) rather than a real stock-out, the
| chef dashboard asks to confirm rather than auto-marking it unavailable.
|
| "Asked and confirmed available" is remembered per item via mp_registry
| (regId='StockDismiss') as a signature of exactly which ingredients were
| short and at what stock level - so the same still-short situation isn't
| asked again on every 5s poll, but the moment that signature changes at
| all (a sale consumes more, a purchase tops it up, etc.) it's treated as
| a fresh situation and asked about again.
*/

$stmt = $conn->prepare("
    SELECT
        m.itemId,
        m.itemName,
        m.category,
        m.image,
        s.rawItemId,
        s.quantity AS requiredQty,
        COALESCE(raw.currentStock, 0) AS currentStock,
        raw.itemName AS rawItemName,
        raw.stockUnit AS rawUnit
    FROM menu_items m
    INNER JOIN subitems s ON s.itemId = m.itemId
    INNER JOIN menu_items raw ON raw.itemId = s.rawItemId
    WHERE m.restaurantId = ?
      AND m.itemType = 'F'
      AND m.isAvailable = 1
      AND " . STOCK_UNIT_NORMALIZE_SQL_STOCK . " < " . STOCK_UNIT_NORMALIZE_SQL_REQUIRED . "
    ORDER BY m.itemName ASC, raw.itemName ASC
");

$stmt->bind_param("i", $restaurantId);
$stmt->execute();
$result = $stmt->get_result();

// Group the flat rows into one entry per item, each carrying its list of
// short ingredients.
$itemsById = [];

while ($row = $result->fetch_assoc()) {
    $itemId = (int)$row["itemId"];

    if (!isset($itemsById[$itemId])) {
        $itemsById[$itemId] = [
            "itemId" => $itemId,
            "itemName" => $row["itemName"],
            "category" => $row["category"],
            "image" => $row["image"],
            "shortIngredients" => [],
        ];
    }

    $itemsById[$itemId]["shortIngredients"][] = [
        "rawItemId" => (int)$row["rawItemId"],
        "rawItemName" => $row["rawItemName"],
        "currentStock" => (float)$row["currentStock"],
        "requiredQty" => (float)$row["requiredQty"],
        "unit" => $row["rawUnit"],
    ];
}

$stmt->close();

$items = array_values($itemsById);

// Drop any item whose short-ingredient signature exactly matches what was
// already dismissed as "Available" for it - nothing has changed since the
// chef confirmed this one, so don't ask again.
$flaggedItems = [];

foreach ($items as $item) {
    $signature = buildLowStockSignature($item["shortIngredients"]);

    $dismissStmt = $conn->prepare(
        "SELECT detail FROM mp_registry
         WHERE restaurantId = ? AND regId = 'StockDismiss' AND description = ?"
    );
    $dismissStmt->bind_param("is", $restaurantId, $item["itemId"]);
    $dismissStmt->execute();
    $dismissed = $dismissStmt->get_result()->fetch_assoc();
    $dismissStmt->close();

    if ($dismissed && $dismissed["detail"] === $signature) {
        continue;
    }

    unset($item["shortIngredients"]);
    $flaggedItems[] = $item;
}

echo json_encode([
    "status" => true,
    "data" => $flaggedItems,
]);

$conn->close();

/** Deterministic signature of exactly which ingredients are short and by
 *  how much - "3:0,7:1.5" (rawItemId:currentStock, sorted). Any change to
 *  stock levels changes this signature, invalidating an old dismissal. */
function buildLowStockSignature($shortIngredients)
{
    $parts = [];

    foreach ($shortIngredients as $ingredient) {
        $parts[] = $ingredient["rawItemId"] . ":" . $ingredient["currentStock"];
    }

    sort($parts);

    return implode(",", $parts);
}
