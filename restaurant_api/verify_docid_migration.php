<?php

header("Content-Type: application/json");
require_once "db.php";

$secret = $_GET['key'] ?? '';

if ($secret !== 'rsm-docid-verify-2026') {
    http_response_code(403);
    echo json_encode(["status" => false, "message" => "Forbidden"]);
    exit;
}

$result = $conn->query(
    "SELECT TABLE_NAME, COLUMN_NAME, DATA_TYPE
     FROM INFORMATION_SCHEMA.COLUMNS
     WHERE TABLE_SCHEMA = DATABASE()
       AND TABLE_NAME IN ('billMain', 'billDetail')
       AND COLUMN_NAME IN ('DocId', 'DocType', 'DateTime', 'billId', 'quantity', 'orderId')
     ORDER BY TABLE_NAME, COLUMN_NAME"
);

$columns = [];
while ($row = $result->fetch_assoc()) {
    $columns[] = $row;
}

echo json_encode(["status" => true, "columns" => $columns]);

$conn->close();
