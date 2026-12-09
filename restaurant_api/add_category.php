<?php

header("Content-Type: application/json");
require_once "db.php";
require_once "auth.php";
$authUser = requireAuth(["Admin"]);

$data = json_decode(
    file_get_contents("php://input"),
    true
);

$name = trim(
    $data['name'] ?? ''
);

$restaurant_id = $authUser["restaurantId"];

if (
    !$name
) {

    echo json_encode([

        "status" => false,

        "message" =>
            "Invalid input"
    ]);

    exit;
}

// 🔍 CHECK DUPLICATE INSIDE SAME RESTAURANT

$check = $conn->prepare(

    "SELECT categId

     FROM menu_categories

     WHERE

        categName = ?

        AND restaurantId = ?"
);

$check->bind_param(
    "si",
    $name,
    $restaurant_id
);

$check->execute();

$result =
    $check->get_result();

if ($result->num_rows > 0) {

    echo json_encode([

        "status" => false,

        "message" =>
            "Category already exists"
    ]);

    exit;
}

// 🔢 NEXT DISPLAY ORDER FOR THIS RESTAURANT ONLY

$orderStmt = $conn->prepare(

    "SELECT

        MAX(displayOrder)
            as max_order

     FROM menu_categories

     WHERE

        restaurantId = ?"
);

$orderStmt->bind_param(
    "i",
    $restaurant_id
);

$orderStmt->execute();

$orderResult =
    $orderStmt->get_result();

$row =
    $orderResult->fetch_assoc();

$nextOrder =
    ($row['max_order'] ?? 0) + 1;

// ➕ INSERT CATEGORY

$stmt = $conn->prepare(

    "INSERT INTO menu_categories (

        restaurantId,

        categName,

        displayOrder

    )

    VALUES (

        ?,

        ?,

        ?

    )"
);

$stmt->bind_param(

    "isi",

    $restaurant_id,

    $name,

    $nextOrder
);

$stmt->execute();

echo json_encode([

    "status" => true,

    "message" =>
        "Category added successfully"
]);

$conn->close();