<?php

header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");

require_once "db.php";
require_once "auth.php";
require_once "customer_order_token.php";

// Hybrid endpoint: called by logged-in staff (waiter/cashier reviewing an
// order) AND by the unauthenticated customer flow (checking their own
// pending order). When a token is present, its restaurantId is used
// instead of the request body's; when absent, falls back to the body
// value so the customer flow keeps working.
$authUser = optionalAuth(["Waiter", "Cashier", "Admin"]);

$data = json_decode(file_get_contents("php://input"), true);

//$table_id = $data['table_id'] ?? null;
$order_id = $data['orderId'] ?? null;
$restaurant_id = $authUser["restaurantId"]
    ?? ($data['restaurantId'] ?? null);

if (
    !$order_id
    || !$restaurant_id
) {
    echo json_encode([
        "status" => false,
        "message" => "Table ID required"
    ]);
    exit;
}

// Customer self-order path (no staff auth token): this endpoint returns the
// full order (items, prices, customer and waiter names), so an outsider must
// not be able to read any order just by guessing its id. Require the
// per-order token issued when the order was placed (fix C4 / RMS-004). Staff
// callers have a real auth token and skip this.
if ($authUser === null) {
    requireCustomerOrderToken(
        $conn,
        $restaurant_id,
        $order_id,
        $data['orderToken'] ?? null
    );
}

try {

    // 1️⃣ Get running order for this table
    $stmt = $conn->prepare(
		"SELECT
        orders.orderId,
        orders.instruction,
        orders.orderType,
		orders.customerName,
		orders.createdAt,
		users.username AS waiterName

		FROM orders

		LEFT JOIN users
			ON users.userId = orders.waiterId

		WHERE orders.orderId = ?
		AND orders.restaurantId = ?"
    );

    $stmt->bind_param(
		"ii",
		$order_id,
		$restaurant_id
	);
	
    $stmt->execute();
    $result = $stmt->get_result();

    if ($result->num_rows == 0) {
        echo json_encode([
            "status" => false,
            "message" => "No running order found"
        ]);
        exit;
    }

    $order = $result->fetch_assoc();

		$item_stmt = $conn->prepare(
			"SELECT

				oi.itemId,

				oi.portionType,

				oi.itemName,

				oi.price,

				(oi.quantity - oi.cancelledQuantity) AS quantity,

				oi.changeType,

				mi.discount

			FROM order_items oi

			JOIN menu_items mi ON oi.itemId = mi.itemId

			 WHERE

				oi.orderId = ?

				AND (oi.quantity - oi.cancelledQuantity) > 0"
		);

    $item_stmt->bind_param("i", $order_id);
    $item_stmt->execute();
    $items_result = $item_stmt->get_result();

    $items = [];

    while ($row = $items_result->fetch_assoc()) {
        $items[] = $row;
    }

    echo json_encode([
        "status" => true,
        "orderId" => $order['orderId'],
		"orderType" => $order['orderType'],
		"customerName" => $order['customerName'],
		"createdAt" => $order['createdAt'],
		"waiterName" => $order['waiterName'],
		"instruction" => $order['instruction'],
        "items" => $items,
    ]);

} catch (Exception $e) {

    echo json_encode([
        "status" => false,
        "message" => "Error fetching order"
    ]);
}

$conn->close();