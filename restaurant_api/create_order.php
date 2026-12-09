<?php

header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");

require_once "db.php";
require_once "auth.php";
require_once "trusted_time.php";
require_once "order_pricing.php";
require_once "table_ownership.php";
// Waiters place dine-in orders; cashiers place counter/takeaway orders
// via the Cashier dashboard's own "Counter Takeaway" flow - both go
// through this same endpoint.
$authUser = requireAuth(["Waiter", "Cashier", "Admin"]);

$data = json_decode(file_get_contents("php://input"), true);

$table_id  = $data['tableId'] ?? null;
$waiter_id = $authUser["userId"];
$items     = $data['items'] ?? [];
$instruction = $data['instruction'] ?? '';
$order_type = $data['orderType'] ?? 'Dine-In';
$customer_name = $data['customerName'] ?? null;
$is_counter_order = $data['is_counter_order'] ?? false;
$restaurant_id = $authUser["restaurantId"];

if ($is_counter_order) {

    $table_id = null;

    $waiter_id = null;
}

if (empty($items) || !$restaurant_id) {
    echo json_encode([
        "status" => false,
        "message" => "Invalid input data"
    ]);
    exit;
}

// Table ownership (H2): a waiter may only open an order on a table that is
// unclaimed or already theirs. Cashier/Admin and counter orders are exempt.
requireWaiterTableAccess($conn, $authUser, $table_id);

// Server-authoritative validation BEFORE any write: the price of each line
// is taken from the menu (never from the client), every item must exist,
// belong to this restaurant and be available, quantities must be sane, and
// a dine-in table must belong to this restaurant. Any bad line rejects the
// whole order so nothing is partially saved.
try {
    if (!$is_counter_order && $table_id !== null) {
        assertTableBelongsToRestaurant($conn, $restaurant_id, $table_id);
    }
    $items = resolveOrderItems($conn, $restaurant_id, $order_type, $items);
} catch (OrderValidationException $e) {
    echo json_encode([
        "status" => false,
        "message" => $e->getMessage()
    ]);
    exit;
}

$conn->begin_transaction();

try {

    // 1️⃣ Insert into orders
    //
    // createdAt is set explicitly from trustedNowString() rather than
    // relying on the orders table's own DEFAULT CURRENT_TIMESTAMP -
    // this host's DB/PHP clock is UTC (see trusted_time.php), which made
    // every order's recorded time ~5.5 hours off from the restaurant's
    // actual Asia/Kolkata wall-clock time.
    $created_at = trustedNowString();

		$stmt = $conn->prepare(


		"INSERT INTO orders (

			restaurantId,
			tableId,
			waiterId,
			status,
			instruction,
			orderType,
			customerName,
			createdAt

		)

		VALUES (
			?,
			?,
			?,
			'Running',
			?,
			?,
			?,
			?
		)"
	);

		$stmt->bind_param(

			"iiissss",

			$restaurant_id,
			$table_id,
			$waiter_id,
			$instruction,
			$order_type,
			$customer_name,
			$created_at
		);
		
    $stmt->execute();
	

    $order_id = $conn->insert_id;

    // 2️⃣ Insert order items
		$item_stmt = $conn->prepare(
			"INSERT INTO order_items (
				orderId,
				itemId,
				portionType,
				itemName,
				price,
				quantity
			)
			VALUES (?, ?, ?, ?, ?, ?)"
		);


	foreach ($items as $item) {

		$item_id  = $item['itemId'];

		$portion_type =
			$item['portionType']
				?? 'FULL';

		$name     = $item['itemName'];

		$price    = $item['price'];

		$quantity = $item['quantity'];

		$item_stmt->bind_param(
			"iissdi",

			$order_id,

			$item_id,

			$portion_type,

			$name,

			$price,

			$quantity
		);

		$item_stmt->execute();
	}

    // 3️⃣ Update table status
	if(!$is_counter_order){
		$update_stmt = $conn->prepare("UPDATE tables SET status='Occupied' WHERE tableId=?");
		$update_stmt->bind_param("i", $table_id);
		$update_stmt->execute();
	}
    $conn->commit();

    echo json_encode([
        "status" => true,
        "message" => "Order created successfully",
        "orderId" => $order_id
    ]);

} catch (Exception $e) {

    $conn->rollback();

    apiError($e->getMessage());
}

$conn->close();