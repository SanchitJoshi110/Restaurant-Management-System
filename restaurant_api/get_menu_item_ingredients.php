<?php

header("Content-Type: application/json");
require_once "db.php";
require_once "auth.php";
require_once "config.php";
$authUser = requireAuth(["Admin", "Cashier"]);

$restaurantId = $authUser["restaurantId"];

$itemId = intval($_GET["itemId"] ?? 0);

if ($itemId <= 0) {
    echo json_encode([
        "status" => false,
        "message" => "Item ID is required"
    ]);
    exit;
}

// Confirm the item belongs to this restaurant before returning its recipe.
$itemStmt = $conn->prepare(
    "SELECT itemId, itemName, image, category
     FROM menu_items
     WHERE itemId = ? AND restaurantId = ?"
);
$itemStmt->bind_param("ii", $itemId, $restaurantId);
$itemStmt->execute();
$item = $itemStmt->get_result()->fetch_assoc();
$itemStmt->close();

if (!$item) {
    echo json_encode([
        "status" => false,
        "message" => "Item not found"
    ]);
    exit;
}

if ($item["image"]) {
    $item["image"] = BASE_URL . $item["image"];
}

$stmt = $conn->prepare(
    "SELECT
        mi.id,
        mi.rawItemId,
        m.itemName AS rawItemName,
        m.image AS rawItemImage,
        mi.quantity,
        mi.unit
     FROM subitems mi
     INNER JOIN menu_items m
        ON m.itemId = mi.rawItemId
     WHERE mi.itemId = ?
     ORDER BY mi.id ASC"
);

$stmt->bind_param("i", $itemId);
$stmt->execute();
$result = $stmt->get_result();

$ingredients = [];

while ($row = $result->fetch_assoc()) {

    if ($row["rawItemImage"]) {
        $row["rawItemImage"] = BASE_URL . $row["rawItemImage"];
    }

    $ingredients[] = $row;
}

$stmt->close();

echo json_encode([
    "status" => true,
    "item" => $item,
    "data" => $ingredients
]);

$conn->close();
