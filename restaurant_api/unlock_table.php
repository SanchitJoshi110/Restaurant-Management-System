<?php

header("Content-Type: application/json");

require_once "db.php";
require_once "auth.php";
$authUser = requireAuth(["Cashier", "Admin"]);

$data = json_decode(
    file_get_contents("php://input"),
    true
);

$table_id =
    $data['tableId'] ?? null;

$restaurant_id = $authUser["restaurantId"];

if (
    !$table_id
) {

    echo json_encode([

        "status" => false
    ]);

    exit;
}

// ✅ BACK TO ACTIVE
//
// Unlock moves a table out of 'Billing'. It should only go back to
// 'Occupied' if the table actually still has a running order; a table with
// no running order must end up 'Free', never stuck 'Occupied' with nothing
// on it (fix H2 / CSH-13).

try {

    $runCheck = $conn->prepare(
        "SELECT 1 FROM orders
         WHERE tableId = ? AND restaurantId = ? AND status = 'Running' LIMIT 1"
    );
    $runCheck->bind_param("ii", $table_id, $restaurant_id);
    $runCheck->execute();
    $hasRunning = $runCheck->get_result()->fetch_assoc();
    $runCheck->close();

    $targetStatus = $hasRunning ? "Occupied" : "Free";

    $stmt = $conn->prepare(

        "UPDATE tables

         SET status=?

         WHERE tableId=?
	 AND restaurantId=?"
    );

    if (!$stmt) {
        throw new Exception(
            "Prepare failed: " . $conn->error
        );
    }

    $stmt->bind_param(
        "sii",
        $targetStatus,
        $table_id,
        $restaurant_id
    );

    if (!$stmt->execute()) {
        throw new Exception(
            "Failed to unlock table: " . $stmt->error
        );
    }

    echo json_encode([

        "status" => true
    ]);

} catch (Exception $e) {

    apiError($e->getMessage());
}

$conn->close();