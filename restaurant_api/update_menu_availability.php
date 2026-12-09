<?php

header("Content-Type: application/json");

require_once "db.php";
require_once "auth.php";
$authUser = requireAuth(["Chef", "Admin"]);

$data = json_decode(

    file_get_contents(
        "php://input"
    ),

    true
);

if (!$data) {
    $data = $_POST;
}

$itemId =
    $data['itemId'] ?? null;

$isAvailable =
    $data['isAvailable'] ?? null;

$restaurantId = $authUser["restaurantId"];

if (

    !$itemId ||

    $isAvailable === null
) {

    echo json_encode([

        "status" => false,

        "message" =>
            "Invalid input"
    ]);

    exit;
}

$stmt = $conn->prepare(

    "UPDATE menu_items

     SET isAvailable = ?

     WHERE
        itemId = ?
        AND restaurantId = ?"
);

$stmt->bind_param(

    "iii",

    $isAvailable,

    $itemId,

    $restaurantId
);

$stmt->execute();

echo json_encode([

    "status" => true,

    "message" =>
        "Availability updated"
]);

$conn->close();