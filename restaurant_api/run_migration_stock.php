<?php

// One-off migration runner for the currentStock/stockUnit columns. Not a
// permanent endpoint - uploaded, triggered once, then deleted from the
// server. Guarded by a secret key so it can't be triggered by anyone else
// finding the URL, and is idempotent (safe to call more than once).

header("Content-Type: application/json");
require_once "db.php";

$secret = $_GET['key'] ?? '';

if ($secret !== 'rsm-stock-migration-2026') {
    http_response_code(403);
    echo json_encode(["status" => false, "message" => "Forbidden"]);
    exit;
}

$existing = [];
$checkStmt = $conn->prepare(
    "SELECT COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS
     WHERE TABLE_SCHEMA = DATABASE()
       AND TABLE_NAME = 'menu_items'
       AND COLUMN_NAME IN ('currentStock', 'stockUnit')"
);
$checkStmt->execute();
$result = $checkStmt->get_result();

while ($row = $result->fetch_assoc()) {
    $existing[] = $row['COLUMN_NAME'];
}
$checkStmt->close();

$ran = [];

if (!in_array('currentStock', $existing, true)) {
    $conn->query(
        "ALTER TABLE menu_items ADD COLUMN currentStock DECIMAL(10,2) DEFAULT NULL AFTER itemType"
    );
    $ran[] = 'currentStock';
}

if (!in_array('stockUnit', $existing, true)) {
    $conn->query(
        "ALTER TABLE menu_items ADD COLUMN stockUnit VARCHAR(20) DEFAULT NULL AFTER currentStock"
    );
    $ran[] = 'stockUnit';
}

echo json_encode([
    "status" => true,
    "message" => "Migration complete",
    "columnsAdded" => $ran,
    "alreadyPresent" => $existing,
]);

$conn->close();
