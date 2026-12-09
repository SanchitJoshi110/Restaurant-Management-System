<?php

header("Content-Type: application/json");

require_once "db.php";
require_once "auth.php";
$authUser = requireAuth(["Chef", "Admin"]);

$restaurantId = $authUser["restaurantId"];

$stmt = $conn->prepare(

    "SELECT

        itemId,
        itemName,
        category,
        isAvailable

     FROM menu_items

     WHERE restaurantId = ?

     ORDER BY
        isAvailable ASC,
        itemName ASC"
);

$stmt->bind_param(
    "i",
    $restaurantId
);

$stmt->execute();

$result =
    $stmt->get_result();

$items = [];

while (
    $row =
        $result->fetch_assoc()
) {

    $row['isAvailable'] =
        (bool)$row['isAvailable'];

    $items[] = $row;
}

echo json_encode([

    "status" => true,

    "data" => $items
]);

$conn->close();