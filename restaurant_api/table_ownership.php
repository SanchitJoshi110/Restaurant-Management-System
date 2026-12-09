<?php

/**
 * Table ownership by waiter (fix H2 / RMS-006).
 *
 * Business rule (owner's decision): the first waiter to open an order on a
 * table "claims" it; after that, only that waiter may act on the table until
 * it is freed (billed). Cashier and Admin are exempt - they must be able to
 * bill and unlock any table.
 *
 * The owner is simply the waiterId on the table's current running order, so
 * no extra column is needed. Ownership clears automatically when the table's
 * orders are completed and the table goes back to Free.
 */

/**
 * Returns ["waiterId" => int, "username" => string] for the waiter who owns
 * this table right now, or null when the table has no running order with a
 * waiter yet (so it is unclaimed and anyone may take it).
 */
function tableOwner($conn, $restaurantId, $tableId)
{
    $stmt = $conn->prepare(
        "SELECT o.waiterId, u.username
         FROM orders o
         LEFT JOIN users u ON u.userId = o.waiterId
         WHERE o.tableId = ?
           AND o.restaurantId = ?
           AND o.status = 'Running'
           AND o.waiterId IS NOT NULL
         ORDER BY o.createdAt ASC, o.orderId ASC
         LIMIT 1"
    );
    $tableId = (int)$tableId;
    $restaurantId = (int)$restaurantId;
    $stmt->bind_param("ii", $tableId, $restaurantId);
    $stmt->execute();
    $row = $stmt->get_result()->fetch_assoc();
    $stmt->close();

    return $row ?: null;
}

/**
 * Guard for waiter actions on a table. Ends the request with a 403 JSON
 * error when the caller is a Waiter acting on a table already owned by a
 * different waiter. No-ops for Cashier/Admin, for counter/takeaway (no
 * table), and when the table is still unclaimed.
 */
function requireWaiterTableAccess($conn, $authUser, $tableId)
{
    if ($authUser === null) {
        return; // customer path - not table-owned
    }
    if ($authUser["role"] !== "Waiter") {
        return; // Cashier / Admin are exempt
    }
    if ($tableId === null || $tableId === "") {
        return; // counter / takeaway order, no table
    }

    $owner = tableOwner($conn, $authUser["restaurantId"], $tableId);

    if ($owner !== null && (int)$owner["waiterId"] !== (int)$authUser["userId"]) {
        http_response_code(403);
        header("Content-Type: application/json");
        echo json_encode([
            "status" => false,
            "message" => "This table is being served by " .
                ($owner["username"] ?? "another waiter") . "."
        ]);
        exit;
    }
}
