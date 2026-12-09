<?php

header("Content-Type: application/json");
require_once "db.php";
require_once "auth.php";
$authUser = requireAuth(["Chef", "Admin"]);

// Clears a single order_items row's chefChangeType badge, fired when the
// chef taps that specific item - deliberately per-item (not per-order),
// unlike the waiter's "Update Order" bulk clear of changeType.

$data = json_decode(file_get_contents("php://input"), true);

$orderItemId = isset($data["orderItemId"]) ? (int)$data["orderItemId"] : 0;
$restaurantId = $authUser["restaurantId"];

if ($orderItemId <= 0) {

    echo json_encode([
        "status" => false,
        "message" => "Order item ID is required."
    ]);

    exit;
}

try {

    // Join back to orders to make sure this item actually belongs to the
    // authenticated chef's restaurant before clearing it.
    $stmt = $conn->prepare(
        "UPDATE order_items oi
         INNER JOIN orders o ON oi.orderId = o.orderId
         SET oi.chefChangeType = 0
         WHERE
            oi.id = ?
            AND o.restaurantId = ?"
    );

    if (!$stmt) {
        throw new Exception("Prepare failed: " . $conn->error);
    }

    $stmt->bind_param("ii", $orderItemId, $restaurantId);

    if (!$stmt->execute()) {
        throw new Exception("Failed to clear item badge: " . $stmt->error);
    }

    $stmt->close();

    echo json_encode([

        "status" => true,

        "message" => "Item badge cleared successfully."

    ]);

} catch (Exception $e) {

    apiError($e->getMessage());
}

$conn->close();
