<?php

header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");

require_once "db.php";
require_once "auth.php";
$authUser = requireAuth(["Cashier", "Admin"]);

$data = json_decode(
    file_get_contents("php://input"),
    true
);

$orderIds =
    $data['orderIds'] ?? [];

$customerName =
    trim(
        $data['customerName'] ?? ''
    );

$customerPhone =
    trim(
        $data['customerPhone'] ?? ''
    );

$restaurantId = $authUser["restaurantId"];

if (
    empty($orderIds) ||
    !$restaurantId
) {

    echo json_encode([

        "status" => false,

        "message" =>
            "Invalid request"
    ]);

    exit;
}

$conn->begin_transaction();

try {

    // Only customerName is stored on the order. The orders table has no
    // customerPhone column, and nothing reads a phone off the order (the
    // phone is captured at billing into billMain), so writing it here was a
    // guaranteed crash (fix H5 / RMS-009). Phone is intentionally dropped.
    $stmt = $conn->prepare(

        "UPDATE orders

         SET

            customerName = ?

         WHERE

            orderId = ?

            AND restaurantId = ?"
    );

    foreach ($orderIds as $orderId) {

        $stmt->bind_param(

            "sii",

            $customerName,

            $orderId,

            $restaurantId
        );

        $stmt->execute();
    }

    $conn->commit();

    echo json_encode([

        "status" => true,

        "message" =>
            "Customer details updated successfully"
    ]);

} catch (Exception $e) {

    $conn->rollback();

    apiError($e->getMessage());
}

$conn->close();