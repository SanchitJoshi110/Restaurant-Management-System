<?php

// One-off: removes billDetail.DateTime's DEFAULT CURRENT_TIMESTAMP so this
// column can never be silently filled in by MySQL - every insert (Sale,
// RawMaterial, Purchase) now explicitly supplies PHP's own date() value.
// Uploaded, triggered once, then deleted. Idempotent and guarded.

header("Content-Type: application/json");
require_once "db.php";

$secret = $_GET['key'] ?? '';

if ($secret !== 'rsm-datetime-nodefault-2026') {
    http_response_code(403);
    echo json_encode(["status" => false, "message" => "Forbidden"]);
    exit;
}

$result = $conn->query("ALTER TABLE billDetail MODIFY COLUMN DateTime DATETIME NOT NULL");

if ($result === false) {
    echo json_encode(["status" => false, "message" => $conn->error]);
    exit;
}

echo json_encode(["status" => true, "message" => "DateTime default removed"]);

$conn->close();
