<?php

header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");

require_once "db.php";
require_once "auth.php";
$authUser = requireAuth(["Waiter", "Admin"]);

$data = json_decode(
    file_get_contents("php://input"),
    true
);

$table_id =
    $data['tableId'] ?? null;

$order_type =
    $data['orderType'] ?? '';

$restaurant_id = $authUser["restaurantId"];

if (
    !$table_id ||
    !$order_type
) {

    echo json_encode([

        "exists" => false
    ]);

    exit;
}

try {

    $stmt = $conn->prepare(

        "SELECT orderId

         FROM orders

         WHERE

            tableId = ?
        AND orderType = ?
        AND status = 'Running'
		AND restaurantId = ?

         LIMIT 1"
    );

    if (!$stmt) {
        throw new Exception(
            "Prepare failed: " . $conn->error
        );
    }

    $stmt->bind_param(
        "isi",
        $table_id,
        $order_type,
        $restaurant_id
    );

    if (!$stmt->execute()) {
        throw new Exception(
            "Failed to check running order: " . $stmt->error
        );
    }

    $result =
        $stmt->get_result();

    if ($result->num_rows > 0) {

        $row =
            $result->fetch_assoc();

        echo json_encode([

            "exists" => true,

            "orderId" =>
                $row['orderId']
        ]);

    } else {

        echo json_encode([

            "exists" => false
        ]);
    }

} catch (Exception $e) {

    apiError($e->getMessage());
}

$conn->close();