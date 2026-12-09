<?php

// One-off: creates mp_registry (general-purpose key/value settings
// registry). Uploaded, triggered once, then deleted. Idempotent and
// guarded.

header("Content-Type: application/json");
require_once "db.php";

$secret = $_GET['key'] ?? '';

if ($secret !== 'rsm-mp-registry-2026') {
    http_response_code(403);
    echo json_encode(["status" => false, "message" => "Forbidden"]);
    exit;
}

$existing = $conn->query(
    "SELECT TABLE_NAME FROM INFORMATION_SCHEMA.TABLES
     WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'mp_registry'"
);

if ($existing->num_rows === 0) {
    $conn->query(
        "CREATE TABLE mp_registry (
            id INT(11) NOT NULL AUTO_INCREMENT,
            restaurantId INT(11) NOT NULL,
            regId VARCHAR(50) NOT NULL,
            description VARCHAR(150) NOT NULL,
            detail VARCHAR(255) NOT NULL,
            createdAt TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (id),
            KEY idx_registry_lookup (restaurantId, regId, description)
        ) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci"
    );
    $created = true;
} else {
    $created = false;
}

echo json_encode(["status" => true, "tableCreated" => $created]);

$conn->close();
