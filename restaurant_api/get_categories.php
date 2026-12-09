<?php

header("Content-Type: application/json");
require_once "db.php";
require_once "auth.php";
$authUser = requireAuth(["Admin"]);

$restaurant_id = $authUser["restaurantId"];

try {

    $stmt = $conn->prepare(

        "SELECT

            categId,

            categName,

            displayOrder

         FROM menu_categories

         WHERE

            restaurantId = ?

         ORDER BY displayOrder ASC"
    );

    $stmt->bind_param(
        "i",
        $restaurant_id
    );

    $stmt->execute();

    $result =
        $stmt->get_result();

    $categories = [];

    while (
        $row =
            $result->fetch_assoc()
    ) {

        $categories[] = $row;
    }

    echo json_encode([

        "status" => true,

        "data" => $categories
    ]);

} catch (Exception $e) {

    apiError($e->getMessage());
}

$conn->close();