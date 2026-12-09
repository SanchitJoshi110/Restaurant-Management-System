<?php

header("Content-Type: application/json");

require_once "db.php";
require_once "auth.php";
$authUser = requireAuth(["Chef", "Admin"]);

$restaurant_id = $authUser["restaurantId"];

$data = [];

// =====================================================
// 🍽 MERGED TABLE CARDS
// =====================================================

$tableStmt = $conn->prepare(

    "SELECT

        orders.tableId,

        tables.tableNumber,

        MIN(orders.createdAt)
            as createdAt,

        MAX(orders.kitchenStatus)
            as kitchenStatus,
			
		MAX(orders.hasChefUpdate) 
			AS hasChefUpdate

     FROM orders

     INNER JOIN tables

        ON tables.tableId = orders.tableId

     WHERE

        orders.status = 'Running'

        AND orders.tableId IS NOT NULL

        AND orders.restaurantId = ?

     GROUP BY orders.tableId

     ORDER BY createdAt ASC"
);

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

        "kitchenStatus" =>
            $table["kitchenStatus"],
			
		"hasChefUpdate" =>
			(int)$table["hasChefUpdate"],
    ];
}

// =====================================================
// 🥡 COUNTER TAKEAWAY
// =====================================================

$takeawayStmt = $conn->prepare(

    "SELECT

		orderId,

		customerName,

		kitchenStatus,

		hasChefUpdate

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

        "kitchenStatus" =>
            $order["kitchenStatus"],
			
		"hasChefUpdate" =>
			(int)$order["hasChefUpdate"],
    ];
}

echo json_encode([

    "status" => true,

    "data" => $data
]);

$conn->close();