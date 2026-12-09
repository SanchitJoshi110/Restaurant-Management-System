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

$orderId = intval($data["orderId"] ?? 0);

$waiterId = $authUser["userId"];

$restaurantId = $authUser["restaurantId"];

if ($orderId <= 0) {

    echo json_encode([

        "status" => false,

        "message" => "Invalid request."

    ]);

    exit;

}

// Table ownership (H2): a waiter can't accept a customer order onto a table
// another waiter is already serving.
$tblStmt = $conn->prepare(
    "SELECT tableId FROM orders
     WHERE orderId = ? AND restaurantId = ? AND status = 'PendingApproval'"
);
$tblStmt->bind_param("ii", $orderId, $restaurantId);
$tblStmt->execute();
$pendingRow = $tblStmt->get_result()->fetch_assoc();
$tblStmt->close();

if ($pendingRow) {
    requireWaiterTableAccess($conn, $authUser, $pendingRow["tableId"]);
}

try {

    $stmt = $conn->prepare(

        "UPDATE orders

         SET

            status = 'Running',

            waiterId = ?

         WHERE

            orderId = ?
		AND restaurantId = ?
		AND status = 'PendingApproval' "

    );

    if (!$stmt) {
        throw new Exception(
            "Prepare failed: " . $conn->error
        );
    }

    $stmt->bind_param(

        "iii",

        $waiterId,

        $orderId,

        $restaurantId

    );

    if (!$stmt->execute()) {
        throw new Exception(
            "Failed to accept order: " . $stmt->error
        );
    }

    // Report honestly: if no row matched (wrong id, another restaurant's
    // order, or already accepted) don't claim success (fix L5 / RMS-025).
    if ($stmt->affected_rows < 1) {
        $stmt->close();
        echo json_encode([
            "status" => false,
            "message" => "Order not found or already accepted."
        ]);
        exit;
    }

    echo json_encode([

        "status" => true,

        "message" => "Order accepted successfully."

    ]);

    $stmt->close();

} catch (Exception $e) {

    apiError($e->getMessage());
}

$conn->close();

?>