<?php

header("Content-Type: application/json");
require_once "db.php";
require_once "auth.php";
$authUser = requireAuth(["Admin", "Cashier"]);

$restaurantId = $authUser["restaurantId"];

$data = json_decode(file_get_contents("php://input"), true);

$search = trim($data['search'] ?? '');
$hasSearch = $search !== '';

$categoryId = intval($data['categoryId'] ?? 0);
$hasCategoryFilter = $categoryId > 0;

$sql = "
    SELECT
        m.itemId,
        m.itemName,
        m.category AS categoryId,
        c.categName AS category,
        m.currentStock,
        m.stockUnit
    FROM menu_items m
    LEFT JOIN menu_categories c
        ON m.category = c.categId
        AND c.restaurantId = m.restaurantId
    WHERE
        m.restaurantId = ?
        AND m.itemType = 'R'";

if ($hasSearch) {
    $sql .= " AND m.itemName LIKE ?";
}

if ($hasCategoryFilter) {
    $sql .= " AND m.category = ?";
}

$sql .= " ORDER BY m.itemName ASC";

$stmt = $conn->prepare($sql);

$types = "i";
$params = [$restaurantId];

if ($hasSearch) {
    $types .= "s";
    $params[] = "%$search%";
}

if ($hasCategoryFilter) {
    $types .= "i";
    $params[] = $categoryId;
}

$stmt->bind_param($types, ...$params);
$stmt->execute();
$result = $stmt->get_result();

$items = [];

while ($row = $result->fetch_assoc()) {
    $items[] = $row;
}

$stmt->close();

echo json_encode([
    "status" => true,
    "data" => $items
]);

$conn->close();
