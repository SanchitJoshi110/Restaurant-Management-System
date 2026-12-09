<?php

// One-off: adds users.mobile (existing rows get '' so NOT NULL doesn't
// fail on current data). Uploaded, triggered once, then deleted.
// Idempotent and guarded.

header("Content-Type: application/json");
require_once "db.php";

$secret = $_GET['key'] ?? '';

if ($secret !== 'rsm-users-mobile-2026') {
    http_response_code(403);
    echo json_encode(["status" => false, "message" => "Forbidden"]);
    exit;
}

$existing = $conn->query(
    "SELECT COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS
     WHERE TABLE_SCHEMA = DATABASE()
       AND TABLE_NAME = 'users'
       AND COLUMN_NAME = 'mobile'"
);

if ($existing->num_rows === 0) {
    $conn->query(
        "ALTER TABLE users ADD COLUMN mobile VARCHAR(15) NOT NULL DEFAULT '' AFTER role"
    );
    $added = true;
} else {
    $added = false;
}

echo json_encode(["status" => true, "columnAdded" => $added]);

$conn->close();
