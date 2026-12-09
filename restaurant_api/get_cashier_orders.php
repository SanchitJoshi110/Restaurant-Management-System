<?php

header("Content-Type: application/json");

require_once "db.php";
require_once "auth.php";
$authUser = requireAuth(["Cashier", "Admin"]);

$restaurant_id = $authUser["restaurantId"];

// ✅ FETCH:
// 1. merged table orders
// 2. standalone counter takeaway orders

$data = [];

// ======================================================
// 🍽 TABLE ORDERS (MERGED)
// ======================================================

$tableStmt = $conn->prepare(

    "SELECT

        orders.tableId,

        tables.tableNumber,

        tables.status

     FROM orders

     INNER JOIN tables

        ON tables.tableId = orders.tableId

     WHERE

        orders.status = 'Running'

        AND orders.tableId IS NOT NULL

        AND orders.restaurantId = ?

     GROUP BY

        orders.tableId,

        tables.tableNumber,

        tables.status

     ORDER BY MIN(orders.createdAt) ASC"
);

if (!$tableStmt) {
    apiError($conn->error);
    exit;
}

$tableStmt->bind_param(
    "i",
    $restaurant_id
);

$tableStmt->execute();

$tableQuery =
    $tableStmt->get_result();
	
while (
    $table =
        $tableQuery->fetch_assoc()
) {

    $data[] = [

        "type" => "table",

        "tableId" =>
            $table["tableId"],

        "tableNumber" =>
            $table["tableNumber"],

        "status" =>
            $table["status"],
    ];
}

// ======================================================
// 🥡 COUNTER TAKEAWAY
// ======================================================

$takeawayStmt = $conn->prepare(

    "SELECT

        orderId,

        customerName

     FROM orders

     WHERE

        status = 'Running'

        AND tableId IS NULL

        AND restaurantId = ?

     ORDER BY createdAt ASC"
);

$takeawayStmt->bind_param(
    "i",
    $restaurant_id
);

$takeawayStmt->execute();

$takeawayQuery =
    $takeawayStmt->get_result();

while (
    $order =
        $takeawayQuery
            ->fetch_assoc()
) {

    $data[] = [

        "type" => "takeaway",

        "orderId" =>
            $order["orderId"],

        "customerName" =>
            $order["customerName"],
    ];
}

echo json_encode([

    "status" => true,

    "data" => $data
]);

$conn->close();