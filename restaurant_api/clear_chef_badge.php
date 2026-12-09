<?php

header("Content-Type: application/json");
require_once "db.php";
require_once "auth.php";
$authUser = requireAuth(["Chef", "Admin"]);

$data = json_decode(file_get_contents("php://input"), true);

$orderId = isset($data["orderId"]) ? (int)$data["orderId"] : 0;
$tableId = isset($data["tableId"]) ? (int)$data["tableId"] : 0;
$restaurantId = $authUser["restaurantId"];

if ($orderId <= 0 && $tableId <= 0) {

    echo json_encode([
        "status" => false,
        "message" => "Order ID or Table ID is required."
    ]);

    exit;
}

$conn->begin_transaction();

try {

    // ==========================================
    // COUNTER ORDER
    // ==========================================

    if ($orderId > 0) {

        // Only the order/table-level "has update" dashboard flag is
        // cleared here now - order_items.changeType belongs to the
        // waiter (cleared in bulk by update_order.php on "Update Order")
        // and order_items.chefChangeType belongs to the chef (cleared
        // per-item by clear_item_chef_badge.php on tap). This endpoint
        // no longer touches order_items at all.

		$stmt = $conn->prepare(

			"UPDATE orders
			 SET hasChefUpdate = 0
			 WHERE
				orderId = ?
				AND restaurantId = ?"

		);

        $stmt->bind_param(

            "ii",

            $orderId,

            $restaurantId
        );

        $stmt->execute();

        $stmt->close();
    }

    // ==========================================
    // TABLE ORDER(S)
    // ==========================================

    else {

		$stmt = $conn->prepare(

			"UPDATE orders

			 SET hasChefUpdate = 0

			 WHERE

				tableId = ?

				AND restaurantId = ?

				AND status = 'Running'"

		);

        $stmt->bind_param(

            "ii",

            $tableId,

            $restaurantId
        );

        $stmt->execute();

        $stmt->close();

        $stmt = $conn->prepare(

            "UPDATE orders

             SET hasCustomerUpdate = 0

             WHERE

                tableId = ?

                AND restaurantId = ?

                AND status = 'Running'"

        );

        $stmt->bind_param(

            "ii",

            $tableId,

            $restaurantId
        );

        $stmt->execute();

        $stmt->close();
    }

    $conn->commit();

    echo json_encode([

        "status" => true,

        "message" => "Chef badges cleared successfully."

    ]);

} catch (Exception $e) {

    $conn->rollback();

    echo json_encode([

        "status" => false,

        "message" => "Failed to clear chef badges."

    ]);
}

$conn->close();