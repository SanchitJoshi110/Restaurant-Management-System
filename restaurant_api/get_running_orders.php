<?php

header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");

require_once "db.php";
require_once "auth.php";
$authUser = requireAuth(["Waiter", "Cashier", "Admin"]);

$data = json_decode(
    file_get_contents("php://input"),
    true
);

$table_id =
    $data['tableId'] ?? null;

$restaurant_id = $authUser["restaurantId"];

if (
    !$table_id
) {

    echo json_encode([

        "status" => false,

        "message" =>
            "Table ID required"
    ]);

    exit;
}

try {

    $stmt = $conn->prepare(

        "SELECT

			orders.orderId,

			orders.customerName,

			orders.orderType,

			orders.kitchenStatus,

			orders.createdAt,

			users.username AS waiterName

		 FROM orders

		 LEFT JOIN users
			ON users.userId = orders.waiterId

         WHERE
            orders.tableId = ?
            AND orders.status = 'Running'
			AND orders.restaurantId = ?

         ORDER BY orders.createdAt ASC"
    );

		$stmt->bind_param(
			"ii",
			$table_id,
			$restaurant_id
		);

    $stmt->execute();

    $result =
        $stmt->get_result();

    $orders = [];

    while (
        $order =
            $result->fetch_assoc()
    ) {

        $order_id =
            $order['orderId'];

        // ✅ FETCH ITEMS
		$itemStmt = $conn->prepare(

			"SELECT

				oi.itemId,
				
				oi.portionType,
				
				oi.itemName,

				oi.price,

				(oi.quantity - oi.cancelledQuantity)
					AS quantity,

				mi.discount

			 FROM order_items oi

			 JOIN menu_items mi ON oi.itemId = mi.itemId

			 WHERE

				oi.orderId = ?

				AND
				(oi.quantity - oi.cancelledQuantity) > 0"
		);

        $itemStmt->bind_param(
            "i",
            $order_id
        );

        $itemStmt->execute();

        $itemResult =
            $itemStmt->get_result();

        $items = [];

        while (
            $item =
                $itemResult
                    ->fetch_assoc()
        ) {

            $items[] = $item;
        }

		$order["items"] = $items;

		$order["customerName"] =

			$order["customerName"];

		$orders[] = $order;
    }

    echo json_encode([

        "status" => true,

        "orders" => $orders
    ]);

} catch (Exception $e) {

    apiError($e->getMessage());
}

$conn->close();
