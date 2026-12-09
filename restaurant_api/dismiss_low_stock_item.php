<?php

header("Content-Type: application/json");

require_once "db.php";
require_once "auth.php";
require_once "stock_unit.php";
$authUser = requireAuth(["Chef", "Admin"]);

$restaurantId = $authUser["restaurantId"];

$data = json_decode(file_get_contents("php://input"), true);

$itemId = intval($data["itemId"] ?? 0);

if ($itemId <= 0) {
    echo json_encode([
        "status" => false,
        "message" => "Item is required"
    ]);
    exit;
}

/*
|--------------------------------------------------------------------------
| Confirm "Actually Available" Despite Low Recorded Stock
|--------------------------------------------------------------------------
|
| The chef tapped "Available" on a low-stock prompt (see
| get_low_stock_items.php) - the raw material entry is probably just
| stale, not the item itself being out. Recomputes the item's current
| short-ingredient signature server-side (never trusts one from the
| client) and remembers it in mp_registry so the same still-short
| situation isn't asked about again until stock actually changes.
*/

$stmt = $conn->prepare("
    SELECT
        s.rawItemId,
        COALESCE(raw.currentStock, 0) AS currentStock
    FROM menu_items m
    INNER JOIN subitems s ON s.itemId = m.itemId
    INNER JOIN menu_items raw ON raw.itemId = s.rawItemId
    WHERE m.itemId = ?
      AND m.restaurantId = ?
      AND m.itemType = 'F'
      AND " . STOCK_UNIT_NORMALIZE_SQL_STOCK . " < " . STOCK_UNIT_NORMALIZE_SQL_REQUIRED . "
    ORDER BY s.rawItemId ASC
");

$stmt->bind_param("ii", $itemId, $restaurantId);
$stmt->execute();
$result = $stmt->get_result();

$parts = [];

while ($row = $result->fetch_assoc()) {
    $parts[] = $row["rawItemId"] . ":" . $row["currentStock"];
}

$stmt->close();

if (empty($parts)) {
    // Nothing is actually short anymore (e.g. someone else already
    // restocked it) - nothing to dismiss, this is already a no-op.
    echo json_encode([
        "status" => true,
        "message" => "Item is no longer low on stock"
    ]);
    exit;
}

sort($parts);
$signature = implode(",", $parts);

$deleteStmt = $conn->prepare(
    "DELETE FROM mp_registry
     WHERE restaurantId = ? AND regId = 'StockDismiss' AND description = ?"
);
$deleteStmt->bind_param("is", $restaurantId, $itemId);
$deleteStmt->execute();
$deleteStmt->close();

$insertStmt = $conn->prepare(
    "INSERT INTO mp_registry (restaurantId, regId, description, detail)
     VALUES (?, 'StockDismiss', ?, ?)"
);
$insertStmt->bind_param("iss", $restaurantId, $itemId, $signature);
$insertStmt->execute();
$insertStmt->close();

echo json_encode([
    "status" => true,
    "message" => "Marked as available"
]);

$conn->close();
