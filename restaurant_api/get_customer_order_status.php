<?php

header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");

require_once "db.php";
require_once "config.php";
require_once "customer_order_token.php";

$data = json_decode(file_get_contents("php://input"), true);

$order_id = $data["orderId"] ?? null;
$restaurant_id = $data["restaurantId"] ?? null;

if (!$order_id || !$restaurant_id) {

    echo json_encode([
        "status" => false,
        "message" => "Invalid input"
    ]);

    exit;
}

// Customer status poll - require the per-order token so only the device that
// placed the order can poll it (fix C4 / RMS-004).
requireCustomerOrderToken(
    $conn,
    $restaurant_id,
    $order_id,
    $data["orderToken"] ?? null
);

try {

    $stmt = $conn->prepare(

        "SELECT status

         FROM orders

         WHERE

            orderId = ?

            AND restaurantId = ?"

    );

    if (!$stmt) {
        throw new Exception(
            "Prepare failed: " . $conn->error
        );
    }

    $stmt->bind_param(

        "ii",

        $order_id,

        $restaurant_id

    );

    if (!$stmt->execute()) {
        throw new Exception(
            "Failed to fetch order status: " . $stmt->error
        );
    }

    $result = $stmt->get_result();

    if ($result->num_rows == 0) {

        echo json_encode([

            "status" => false,

            "message" => "Order not found"

        ]);

        exit;
    }

    $order = $result->fetch_assoc();

    echo json_encode([

        "status" => true,

        "orderStatus" => $order["status"]

    ]);

} catch (Exception $e) {

    apiError($e->getMessage());
}

$conn->close();