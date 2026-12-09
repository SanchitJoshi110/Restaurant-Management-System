<?php

header("Content-Type: application/json");

require_once "db.php";
require_once "auth.php";
require_once "table_ownership.php";
$authUser = requireAuth(["Waiter", "Admin"]);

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

        "status" => false,

        "message" =>
            "Table ID required"
    ]);

    exit;
}

// Table ownership (H2): only the owning waiter (or Cashier/Admin) may send
// this table to billing.
requireWaiterTableAccess($conn, $authUser, $table_id);

// A table with no running order must not be pushed into 'Billing'
// (fix H2 / WTR-33) - there is nothing to bill.
$runCheck = $conn->prepare(
    "SELECT 1 FROM orders
     WHERE tableId = ? AND restaurantId = ? AND status = 'Running' LIMIT 1"
);
$runCheck->bind_param("ii", $table_id, $restaurant_id);
$runCheck->execute();
$hasRunning = $runCheck->get_result()->fetch_assoc();
$runCheck->close();

if (!$hasRunning) {
    echo json_encode([
        "status" => false,
        "message" => "No active order on this table."
    ]);
    exit;
}

// ✅ UPDATE TABLE STATUS

try {

    $stmt = $conn->prepare(

        "UPDATE tables

         SET status='Billing'

         WHERE tableId=?
	 AND restaurantId=?"
    );

    if (!$stmt) {
        throw new Exception(
            "Prepare failed: " . $conn->error
        );
    }

    $stmt->bind_param(
        "ii",
        $table_id,
        $restaurant_id
    );

    if (!$stmt->execute()) {
        throw new Exception(
            "Failed to mark table for billing: " . $stmt->error
        );
    }

    echo json_encode([

        "status" => true,

        "message" =>
            "Table marked for billing"
    ]);

} catch (Exception $e) {

    apiError($e->getMessage());
}

$conn->close();