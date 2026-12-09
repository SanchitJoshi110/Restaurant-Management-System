<?php

// One-off: adds billMain.userId (nullable - historical bills can't be
// attributed). Uploaded, triggered once, then deleted. Idempotent and
// guarded.

header("Content-Type: application/json");
require_once "db.php";

$secret = $_GET['key'] ?? '';

if ($secret !== 'rsm-billmain-userid-2026') {
    http_response_code(403);
    echo json_encode(["status" => false, "message" => "Forbidden"]);
    exit;
}

$existing = $conn->query(
    "SELECT COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS
     WHERE TABLE_SCHEMA = DATABASE()
       AND TABLE_NAME = 'billMain'
       AND COLUMN_NAME = 'userId'"
);

if ($existing->num_rows === 0) {
    $conn->query(
        "ALTER TABLE billMain ADD COLUMN userId INT(11) DEFAULT NULL AFTER DocType"
    );
    $added = true;
} else {
    $added = false;
}

echo json_encode(["status" => true, "columnAdded" => $added]);

$conn->close();
