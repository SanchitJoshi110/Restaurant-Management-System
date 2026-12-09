<?php

// One-off: widens DocType to VARCHAR(20) (was VARCHAR(10), too short for
// 'RawMaterial') and repairs rows already truncated to 'RawMateria'.
// Uploaded, triggered once, then deleted. Idempotent and guarded.

header("Content-Type: application/json");
require_once "db.php";

$secret = $_GET['key'] ?? '';

if ($secret !== 'rsm-doctype-widen-2026') {
    http_response_code(403);
    echo json_encode(["status" => false, "message" => "Forbidden"]);
    exit;
}

$conn->query("ALTER TABLE billDetail MODIFY COLUMN DocType VARCHAR(20) NOT NULL DEFAULT 'Sale'");
$conn->query("ALTER TABLE billMain MODIFY COLUMN DocType VARCHAR(20) NOT NULL DEFAULT 'Sale'");

$result = $conn->query("UPDATE billDetail SET DocType = 'RawMaterial' WHERE DocType = 'RawMateria'");

if ($result === false) {
    echo json_encode(["status" => false, "message" => $conn->error]);
    exit;
}

echo json_encode([
    "status" => true,
    "message" => "DocType widened and truncated rows repaired",
    "rowsFixed" => $conn->affected_rows,
]);

$conn->close();
