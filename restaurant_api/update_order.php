<?php

header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");

require_once "db.php";
require_once "auth.php";
require_once "order_pricing.php";
require_once "customer_order_token.php";
require_once "table_ownership.php";

// Hybrid endpoint: called by logged-in waiters/cashiers (editing a
// running order, including a cashier editing a counter/takeaway order)
// AND by the unauthenticated customer self-order flow via the shared
// FinalOrderScreen (updatedBy: "customer"). When a token is present, its
// restaurantId is used instead of the request body's; when absent, falls
// back to the body value so the customer flow keeps working.
$authUser = optionalAuth(["Waiter", "Cashier", "Admin"]);

$data = json_decode(file_get_contents("php://input"), true);

$order_id = $data['orderId'] ?? null;
$items    = $data['items'] ?? [];
$instruction = $data['instruction'] ?? '';
$restaurant_id = $authUser["restaurantId"]
    ?? ($data['restaurantId'] ?? null);
$updatedBy = $data['updatedBy'] ?? 'waiter';

if (
    !$order_id
    || !$restaurant_id
    || empty($items)
) {
    echo json_encode([
        "status" => false,
        "message" => "Invalid input data"
    ]);
    exit;
}

// Confirm the order exists and belongs to this restaurant, and get its
// orderType for server-side pricing. This also stops a caller from
// modifying another restaurant's order by passing a foreign orderId.
$orderLookup = $conn->prepare(
    "SELECT orderType, tableId FROM orders WHERE orderId = ? AND restaurantId = ?"
);
$orderLookup->bind_param("ii", $order_id, $restaurant_id);
$orderLookup->execute();
$orderRow = $orderLookup->get_result()->fetch_assoc();
$orderLookup->close();

if (!$orderRow) {
    echo json_encode([
        "status" => false,
        "message" => "Order not found"
    ]);
    exit;
}

// Customer self-order path (no staff auth token): require the per-order
// secret token issued when the order was placed (fix C4 / RMS-004).
if ($authUser === null) {
    requireCustomerOrderToken(
        $conn,
        $restaurant_id,
        $order_id,
        $data['orderToken'] ?? null
    );
}

// Table ownership (H2): a waiter may only edit an order on a table that is
// theirs. Cashier/Admin and the customer path are exempt.
requireWaiterTableAccess($conn, $authUser, $orderRow["tableId"]);

// Server-authoritative validation/pricing: prices come from the menu, not
// the client; items must belong to this restaurant and be available; a bad
// line rejects the whole update.
try {
    $items = resolveOrderItems(
        $conn,
        $restaurant_id,
        $orderRow["orderType"],
        $items
    );
} catch (OrderValidationException $e) {
    echo json_encode([
        "status" => false,
        "message" => $e->getMessage()
    ]);
    exit;
}

$conn->begin_transaction();



try {
	
		$existingItems = [];

		$existingStmt = $conn->prepare(
			"SELECT
				itemId,
				portionType,
				itemName,
				quantity,
				cancelledQuantity
			 FROM order_items
			 WHERE orderId = ?"
		);

		$existingStmt->bind_param(
			"i",
			$order_id
		);

		$existingStmt->execute();

		$existingResult =
			$existingStmt->get_result();

		while (
			$row =
			$existingResult->fetch_assoc()
		) {

			$key =

				$row["itemId"] .

				"_" .

				$row["portionType"];

			$existingItems[$key] = $row;
		}
			
		// 🔥 Update special instruction
		$instructionStmt = $conn->prepare(
			"UPDATE orders 
			 SET instruction=? 
			 WHERE orderId=? 
			 AND restaurantId = ?"
		);

		$instructionStmt->bind_param(
			"sii",
			$instruction,
			$order_id,
			$restaurant_id
		);

		$instructionStmt->execute();

    // Tracks whether anything new was sent to the kitchen, so a ticket that
    // was already READY can be re-opened for the chef (fix M2 / RMS-014).
		$itemsAddedOrIncreased = false;

    // Loop through items sent from Flutter
		foreach ($items as $item) {

			$item_id = $item['itemId'];

			$portion_type =
				$item['portionType'];

			$name = $item['itemName'];

			$price = $item['price'];

			$quantity = $item['quantity'];

			$item_key =

				$item_id .

				"_" .

				$portion_type;

			// Check if item already exists in this order - $existingItems
			// was already loaded from this exact orderId moments ago in
			// this same transaction, so nothing can have changed since;
			// no need to ask the database again.

			if (isset($existingItems[$item_key])) {

				$existingQuantity =

					$existingItems[$item_key]["quantity"];

				$cancelledQuantity =

					$existingItems[$item_key]["cancelledQuantity"];

				$remainingQuantity =

					$existingQuantity
					-
					$cancelledQuantity;

				// Quantity increased

				if (

					$quantity > $remainingQuantity

				) {

					$newQuantity =

						$existingQuantity
						+
						(
							$quantity
							-
							$remainingQuantity
						);

					$update_stmt = $conn->prepare(

						"UPDATE order_items

						SET

							quantity = ?,

								changeType = 2,

							chefChangeType = 2

							WHERE

								orderId = ?

								AND itemId = ?

								AND portionType = ?"
												);

					$update_stmt->bind_param(

						"iiis",

							$newQuantity,

						$order_id,

						$item_id,

						$portion_type
					);

					$update_stmt->execute();
									$itemsAddedOrIncreased = true;
				}

				// Quantity decreased

				else if (

					$quantity < $remainingQuantity

				) {

					$newCancelledQuantity =

						$cancelledQuantity
						+
						(
							$remainingQuantity
							-
							$quantity
						);

					$update_stmt = $conn->prepare(

						"UPDATE order_items

						SET

							cancelledQuantity = ?,

								changeType = 3,

							chefChangeType = 3

						 WHERE

							orderId = ?

							AND itemId = ?

							AND portionType = ?"
					);

					$update_stmt->bind_param(

						"iiis",

							$newCancelledQuantity,

						$order_id,

						$item_id,

						$portion_type
					);

					$update_stmt->execute();
				}

				// Quantity unchanged: nothing to update here. The line keeps its
				// stored menu-price snapshot and the client can no longer
				// change the price, so this branch is intentionally a no-op.
				else {
					// no-op
				}

			} else {

				// Insert new item

				$insert_stmt = $conn->prepare(

					"INSERT INTO order_items (

							orderId,
							itemId,
							portionType,
							itemName,
							price,
							quantity,
							changeType,
							chefChangeType

						)

						VALUES (

							?, ?, ?, ?, ?, ?, 1, 1

						)"
				);

				$insert_stmt->bind_param(

					"iissdi",

					$order_id,

					$item_id,

					$portion_type,

					$name,

					$price,
					
					$quantity
				);
				
				$insert_stmt->execute();

					$itemsAddedOrIncreased = true;
				
			}
		}

	$cartItems = [];

	foreach ($items as $item) {

		$cartItems[] =

			$item["itemId"]

			. "_"

			. $item["portionType"];
	}
	
	if ($updatedBy == "customer") {

		$customerUpdateStmt = $conn->prepare(

			"UPDATE orders
			 SET hasCustomerUpdate = 1
			 WHERE orderId = ?"

		);

		$customerUpdateStmt->bind_param(

			"i",

			$order_id

		);

		$customerUpdateStmt->execute();
	}

	// Removed-item availability lookup, batched: collect every item that
	// was dropped from the cart first, then run a single query for all of
	// them instead of one SELECT per removed item.

	$removedItemIds = [];

	foreach ($existingItems as $existingKey => $existingItem) {

		if (!in_array($existingKey, $cartItems)) {

			$removedItemIds[] = (int)$existingItem["itemId"];
		}
	}

	$removedItemIds = array_values(array_unique($removedItemIds));

	$availabilityByItemId = [];

	if (!empty($removedItemIds)) {

		$placeholders = implode(
			",",
			array_fill(0, count($removedItemIds), "?")
		);

		$availabilityStmt = $conn->prepare(
			"SELECT itemId, isAvailable
			 FROM menu_items
			 WHERE restaurantId = ?
			   AND itemId IN ($placeholders)"
		);

		$types = "i" . str_repeat("i", count($removedItemIds));
		$params = array_merge([$restaurant_id], $removedItemIds);

		$availabilityStmt->bind_param($types, ...$params);

		$availabilityStmt->execute();

		$availabilityResult = $availabilityStmt->get_result();

		while ($row = $availabilityResult->fetch_assoc()) {
			$availabilityByItemId[(int)$row["itemId"]] =
				$row["isAvailable"] == 1;
		}
	}

	foreach (

		$existingItems as

		$existingKey =>

		$existingItem

	) {

		if (

			!in_array(

				$existingKey,

				$cartItems
			)

		) {

			$existingItemId =

				$existingItem["itemId"];

			$existingPortionType =

				$existingItem["portionType"];

			// Same "not found -> treat as available" default the original
			// per-item query used when it returned zero rows.
			$isAvailable =
				$availabilityByItemId[(int)$existingItemId] ?? true;

			$existingQuantity =

				$existingItem["quantity"];

			$cancelledQuantity =

				$existingItem["cancelledQuantity"];

			$remainingQuantity =

				$existingQuantity

				-

				$cancelledQuantity;

			// Skip if already fully cancelled

			if (

				$remainingQuantity <= 0

			) {

				continue;
			}

			if (!$isAvailable) {

				$deleteStmt = $conn->prepare(

					"DELETE FROM order_items

					 WHERE

						orderId = ?

						AND itemId = ?

						AND portionType = ?"
				);

				$deleteStmt->bind_param(

					"iis",

					$order_id,

					$existingItemId,

					$existingPortionType
				);

				$deleteStmt->execute();

			} else {

				$newCancelledQuantity =

					$cancelledQuantity

					+

					$remainingQuantity;

				$cancelStmt = $conn->prepare(

					"UPDATE order_items

					 SET cancelledQuantity = ?,
					 changeType = 3,
					 chefChangeType = 3

					 WHERE

						orderId = ?

						AND itemId = ?

						AND portionType = ?"
				);

				$cancelStmt->bind_param(

					"iiis",

					$newCancelledQuantity,

					$order_id,

					$existingItemId,

					$existingPortionType
				);

				$cancelStmt->execute();
			}
		}
	}
	
		if ($updatedBy == "waiter") {

			$clearUpdateStmt = $conn->prepare(

				"UPDATE orders
				 SET 
					hasCustomerUpdate = 0,
					hasChefUpdate = 1
				 WHERE orderId = ?"

			);

			$clearUpdateStmt->bind_param(

				"i",

				$order_id

			);

			$clearUpdateStmt->execute();
			$clearUpdateStmt->close();

			// Waiter has now seen/actioned these changes - clear the
			// waiter-facing flag. chefChangeType is a separate column and
			// is deliberately left untouched here: the chef hasn't seen
			// the updated order yet, and clears it themselves per-item.
			$clearChangeTypeStmt = $conn->prepare(
				"UPDATE order_items
				 SET changeType = 0
				 WHERE orderId = ?"
			);

			$clearChangeTypeStmt->bind_param(
				"i",
				$order_id
			);

			$clearChangeTypeStmt->execute();
			$clearChangeTypeStmt->close();
		}


	// Re-open the kitchen ticket when new/extra items were sent, so a chef
	// who had marked it READY sees the additions as work to do (M2/RMS-014).
	if ($itemsAddedOrIncreased) {
		$reopenStmt = $conn->prepare(
			"UPDATE orders SET kitchenStatus = 'NEW' WHERE orderId = ? AND restaurantId = ?"
		);
		$reopenStmt->bind_param("ii", $order_id, $restaurant_id);
		$reopenStmt->execute();
		$reopenStmt->close();
	}

	$conn->commit();

	echo json_encode([
		"status" => true,
		"message" => "Order updated successfully"
	]);
	
	}

catch (Exception $e) { $conn->rollback(); echo json_encode([ "status" => false, "message" => "Order update failed" ]); }

$conn->close();