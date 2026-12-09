<?php

// One-off backfill: fills menu_items.stockUnit for Raw Material items that
// don't have one yet, using the unit recorded against them in subitems
// (their earliest recipe usage). Uploaded, triggered once, then deleted -
// same pattern as run_migration_stock.php. Idempotent (only touches rows
// where stockUnit IS NULL) and guarded by a secret key.

header("Content-Type: application/json");
require_once "db.php";

$secret = $_GET['key'] ?? '';

if ($secret !== 'rsm-stock-unit-backfill-2026') {
    http_response_code(403);
    echo json_encode(["status" => false, "message" => "Forbidden"]);
    exit;
}

$result = $conn->query(
    "UPDATE menu_items m
     JOIN (
         SELECT rawItemId, MIN(id) AS minId
         FROM subitems
         GROUP BY rawItemId
     ) grp ON grp.rawItemId = m.itemId
     JOIN subitems s ON s.id = grp.minId
     SET m.stockUnit = s.unit
     WHERE m.itemType = 'R'
       AND m.stockUnit IS NULL"
);

if ($result === false) {
    echo json_encode(["status" => false, "message" => $conn->error]);
    exit;
}

echo json_encode([
    "status" => true,
    "message" => "Backfill complete",
    "rowsUpdated" => $conn->affected_rows,
]);

$conn->close();
