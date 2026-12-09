<?php

header("Content-Type: application/json");

require_once "db.php";
require_once "auth.php";

// Hybrid endpoint: called by logged-in staff (waiter checking unavailable
// items) AND by the unauthenticated customer self-order flow via the
// shared FinalOrderScreen. When a token is present, its restaurantId is
// used instead of the query string's; when absent, falls back to the
// query value so the customer flow keeps working.
$authUser = optionalAuth(["Waiter", "Chef", "Cashier", "Admin"]);

$restaurantId = $authUser["restaurantId"]
    ?? ($_GET['restaurantId'] ?? null);

if (!$restaurantId) {

    echo json_encode([

        "status" => false,

        "message" =>
            "Restaurant ID required"
    ]);

    exit;
}

// menu_items.category is a foreign key (menu_categories.categId), not a
// display name - joining here the same way get_menu.php does, otherwise
// the raw category ID number (e.g. "10") gets shown to the chef instead
// of an actual category name.
$stmt = $conn->prepare(

    "SELECT

        m.itemId,
        m.itemName,
        c.categName AS category,
        m.image

     FROM menu_items m

     LEFT JOIN menu_categories c
        ON m.category = c.categId
        AND c.restaurantId = m.restaurantId

     WHERE

        m.restaurantId = ?

        AND m.isAvailable = 0

     ORDER BY m.itemName ASC"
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

    $items[] = $row;
}

echo json_encode([

    "status" => true,

    "data" => $items
]);

$conn->close();