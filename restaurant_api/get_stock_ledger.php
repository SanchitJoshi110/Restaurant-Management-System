<?php

header("Content-Type: application/json");
require_once "db.php";
require_once "auth.php";
$authUser = requireAuth(["Admin", "Cashier"]);

$restaurantId = $authUser["restaurantId"];

$data = json_decode(file_get_contents("php://input"), true);

$search = trim($data["search"] ?? "");
$hasSearch = $search !== "";

$itemId = intval($data["itemId"] ?? 0);
$hasItemFilter = $itemId > 0;

$page = intval($data["page"] ?? 1);
if ($page < 1) {
    $page = 1;
}

$pageSize = intval($data["pageSize"] ?? 50);
if ($pageSize < 1) {
    $pageSize = 50;
}

$offset = ($page - 1) * $pageSize;

// Stock-affecting billDetail rows (Purchase/RawMaterial) never have their
// own restaurantId - they're scoped through the raw material's itemId,
// same as Sale rows are scoped through billMain.
$sql = "
    SELECT
        bd.billDetailId,
        bd.DocType,
        bd.DocId,
        bd.itemId,
        bd.itemName,
        bd.quantity,
        bd.DateTime,
        m.stockUnit,
        m.currentStock
    FROM billDetail bd
    INNER JOIN menu_items m ON m.itemId = bd.itemId
    WHERE
        m.restaurantId = ?
        AND bd.DocType IN ('Purchase', 'RawMaterial')";

if ($hasSearch) {
    $sql .= " AND bd.itemName LIKE ?";
}

if ($hasItemFilter) {
    $sql .= " AND bd.itemId = ?";
}

$sql .= " ORDER BY bd.DateTime DESC, bd.billDetailId DESC LIMIT ? OFFSET ?";

$stmt = $conn->prepare($sql);

$types = "i";
$params = [$restaurantId];

if ($hasSearch) {
    $types .= "s";
    $params[] = "%$search%";
}

if ($hasItemFilter) {
    $types .= "i";
    $params[] = $itemId;
}

$types .= "ii";
$params[] = $pageSize;
$params[] = $offset;

$stmt->bind_param($types, ...$params);
$stmt->execute();
$result = $stmt->get_result();

$rows = [];

while ($row = $result->fetch_assoc()) {
    $rows[] = $row;
}

$stmt->close();

echo json_encode([
    "status" => true,
    "data" => $rows,
    "page" => $page,
    "pageSize" => $pageSize
]);

$conn->close();
