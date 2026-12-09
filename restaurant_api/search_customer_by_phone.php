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

$phone =
    trim(
        $data['phone'] ?? ''
    );

$restaurantId = $authUser["restaurantId"];

if (
    empty($phone) ||
    !$restaurantId
) {

    echo json_encode([

        "status" => false,

        "message" =>
            "Phone number and restaurant ID required"
    ]);

    exit;
}

try {

    $stmt = $conn->prepare(

        "SELECT DISTINCT

            customerName

         FROM billMain

         WHERE

            customerPhone = ?

            AND restaurantId = ?

            AND customerName IS NOT NULL

            AND customerName <> ''

         ORDER BY

            paidAt DESC"
    );

    $stmt->bind_param(

        "si",

        $phone,

        $restaurantId
    );

    $stmt->execute();

    $result =
        $stmt->get_result();

    $names = [];

    while (
        $row =
            $result->fetch_assoc()
    ) {

        $names[] =

            $row[
                'customerName'
            ];
    }

    echo json_encode([

        "status" => true,

        "data" => $names
    ]);

} catch (Exception $e) {

    apiError($e->getMessage());
}

$conn->close();