<?php

header("Content-Type: application/json");

require_once "db.php";
require_once "auth.php";
$authUser = requireAuth(["Chef", "Admin"]);

// ✅ SUPPORT BOTH:
// 1. table-based kitchen orders
// 2. counter takeaway orders

$orderId = $_GET['orderId'] ?? null;

$tableId = $_GET['tableId'] ?? null;

$restaurantId = $authUser["restaurantId"];

if (
    (!$orderId && !$tableId)
) {

    echo json_encode([

        "status" => false,

        "message" => "Invalid request"
    ]);

    exit;
}

$items = [];

$instruction = "";

$kitchenStatus = "NEW";

// ✅ COUNTER TAKEAWAY
// LOAD SINGLE ORDER

if ($orderId) {

    $orderStmt = $conn->prepare(

        "SELECT

            orderId,
            instruction,
            kitchenStatus,
            orderType

         FROM orders

         WHERE orderId = ? AND restaurantId = ?"
    );

		$orderStmt->bind_param(
			"ii",
			$orderId,
			$restaurantId
		);

} else {

    // ✅ TABLE ORDERS
    // LOAD MERGED ORDERS

    $orderStmt = $conn->prepare(

        "SELECT

            orderId,
            instruction,
            kitchenStatus,
            orderType

         FROM orders

         WHERE
            tableId = ?
            AND status = 'Running'
			AND restaurantId = ?"

    );

		$orderStmt->bind_param(
			"ii",
			$tableId,
			$restaurantId
		);
}

$orderStmt->execute();

$orderResult =
    $orderStmt->get_result();

while (
    $order =
        $orderResult->fetch_assoc()
) {

    $currentOrderId =
        $order['orderId'];

    // ✅ MERGE INSTRUCTIONS

		if (!empty($order['instruction'])) {

			$instruction .=

				"[" .

				$order['orderType'] .

				"] " .

				$order['instruction'] .

				"\n";
		}

    // ✅ TRACK STATUS

    $kitchenStatus =
        $order['kitchenStatus'];

    // ✅ FETCH ITEMS

	$itemStmt = $conn->prepare(

		"SELECT

			id,

			orderId,

			itemName,

			portionType,

			quantity,

			cancelledQuantity,

			chefChangeType

		FROM order_items

		WHERE orderId = ?"
	);

    $itemStmt->bind_param(
        "i",
        $currentOrderId
    );

    $itemStmt->execute();

    $itemResult =
        $itemStmt->get_result();

	while (
		$row =
			$itemResult->fetch_assoc()
	) {

		$orderedQuantity =
			(int)$row["quantity"];

		$cancelledQuantity =
			(int)$row["cancelledQuantity"];

		$remainingQuantity =
			$orderedQuantity
			-
			$cancelledQuantity;

		// ✅ Remaining quantity

		if ($remainingQuantity > 0) {
			$items[] = [

				"id" => (int)$row["id"],

				"orderId" => (int)$row["orderId"],

				"itemName" => $row["itemName"],

				"portionType" => $row["portionType"],

				"quantity" => $remainingQuantity,

				"chefChangeType" => (int)$row["chefChangeType"],

				"isCancelled" => false,

				"orderType" => $order['orderType']

			];
		}

		// ✅ Cancelled quantity

		if ($cancelledQuantity > 0) {

			$items[] = [

				"id" => (int)$row["id"],

				"orderId" => (int)$row["orderId"],

				"itemName" => $row["itemName"],

				"portionType" => $row["portionType"],

				"quantity" => $cancelledQuantity,

				"chefChangeType" => (int)$row["chefChangeType"],

				"isCancelled" => true,

				"orderType" => $order['orderType']

			];
		}
	}
}

echo json_encode([

    "status" => true,

    "instruction" =>
        trim($instruction),

    "kitchenStatus" =>
        $kitchenStatus,

    "items" => $items
]);

$conn->close();