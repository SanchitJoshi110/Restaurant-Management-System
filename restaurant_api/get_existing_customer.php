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

$customers = [];

try {

    foreach ($orderIds as $orderId) {

        $stmt = $conn->prepare(

            "SELECT

                customerName,

             FROM orders

             WHERE

                orderId = ?

                AND restaurantId = ?"
        );

        $stmt->bind_param(

            "ii",

            $orderId,

            $restaurantId
        );

        $stmt->execute();

        $result =
            $stmt->get_result();

        if (
            $result->num_rows > 0
        ) {

            $row =
                $result->fetch_assoc();

            $name =
                trim(
                    $row[
                        'customerName'
                    ] ?? ''
                );

            // $phone =
            //     trim(
            //         $row[
            //             'customerPhone'
            //         ] ?? ''
            //     );

            // if (
            //     !empty($name) ||
            //     !empty($phone)
            // )
            if (
                !empty($name) 
            ) {

                $key =
                    $name;
                $customers[
                    $key
                ] = [

                    "name" =>
                        $name,
                ];
            }
        }
    }

    $customers =
        array_values(
            $customers
        );

    // ====================================
    // NO CUSTOMER FOUND
    // ====================================

    if (
        count($customers) == 0
    ) {

        echo json_encode([

            "status" => true,

            "mode" => "empty"
        ]);

        exit;
    }

    // ====================================
    // SINGLE CUSTOMER FOUND
    // ====================================

    if (
        count($customers) == 1
    ) {

        echo json_encode([

            "status" => true,

            "mode" => "single",

            "customer" =>
                $customers[0]
        ]);

        exit;
    }

    // ====================================
    // MULTIPLE CUSTOMERS FOUND
    // ====================================

    echo json_encode([

        "status" => true,

        "mode" => "multiple",

        "customers" =>
            $customers
    ]);

} catch (Exception $e) {

    apiError($e->getMessage());
}

$conn->close();