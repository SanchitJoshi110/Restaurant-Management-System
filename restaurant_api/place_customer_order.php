<?php

header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");

require_once "db.php";
require_once "trusted_time.php";
require_once "order_pricing.php";
require_once "customer_order_token.php";

$data = json_decode(file_get_contents("php://input"), true);

$table_id  = $data['tableId'] ?? null;
$items     = $data['items'] ?? [];
$instruction = $data['instruction'] ?? '';
$order_type = "Dine-In";
$customer_name = $data['customerName'] ?? null;
//$customer_phone = $data['customerPhone'] ?? null;
$restaurant_id = $data['restaurantId'] ?? null;


if (empty($items) || !$restaurant_id) {
    echo json_encode([
        "status" => false,
        "message" => "Invalid input data"
    ]);
    exit;
}

// Same server-authoritative validation/pricing as the staff order endpoints:
// the customer's device cannot set prices, order items it shouldn't, or
// unavailable items; a bad line rejects the whole order.
try {
    if ($table_id !== null) {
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
    // relying on the orders table's own DEFAULT CURRENT_TIMESTAMP - this
    // host's DB/PHP clock is UTC (see trusted_time.php), which made every
    // order's recorded time ~5.5 hours off from the restaurant's actual
    // Asia/Kolkata wall-clock time.
    $created_at = trustedNowString();

		$stmt = $conn->prepare(


		"INSERT INTO orders (

			restaurantId,
			tableId,
			status,
			instruction,
			orderType,
			customerName,
			createdAt
		)

		VALUES (
			?,
			?,
			'PendingApproval',
			?,
			?,
			?,
			?
		)"
	);

		$stmt->bind_param(

			"iissss",

			$restaurant_id,
			$table_id,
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
	
	$update_stmt = $conn->prepare(
    "UPDATE tables
     SET status='Occupied'
     WHERE tableId=?"
	);

	$update_stmt->bind_param(
		"i",
		$table_id
	);

	$update_stmt->execute();

    // Per-order secret token (C4): only the device that placed this order
    // can later view or edit it. Returned once here; the customer app stores
    // it and must send it back on every subsequent read/update of this order.
    $order_token = issueCustomerOrderToken($conn, $restaurant_id, $order_id);

    $conn->commit();

    echo json_encode([
        "status" => true,
        "message" => "Order created successfully",
        "orderId" => $order_id,
        "orderToken" => $order_token
    ]);

} catch (Exception $e) {

    $conn->rollback();

    apiError($e->getMessage());
}

$conn->close();