<?php

header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");

require_once "db.php";
require_once "auth.php";
$authUser = requireAuth(["Waiter", "Cashier", "Admin"]);

$restaurant_id = $authUser["restaurantId"];

$sql =

"SELECT

    tables.tableId,

    tables.tableNumber,

    tables.status,

    latest_order.kitchenStatus AS kitchenStatus,

    latest_order.hasCustomerUpdate AS hasCustomerUpdate,

EXISTS (

    SELECT 1

    FROM orders o

    INNER JOIN order_items oi

        ON oi.orderId = o.orderId

    INNER JOIN menu_items mi

        ON mi.itemName = oi.itemName

        AND mi.restaurantId = o.restaurantId

    WHERE

        o.tableId = tables.tableId

        AND o.status = 'Running'

        AND mi.isAvailable = 0

        AND (

            oi.quantity -

            oi.cancelledQuantity

        ) > 0

) as hasUnavailableItems

 FROM tables

 LEFT JOIN orders latest_order

    ON latest_order.orderId = (

        -- Same 'latest running order for this table' lookup the two
        -- original correlated subqueries each ran separately - now run
        -- once, then both kitchenStatus/hasCustomerUpdate are read off
        -- that single matched orders row via the JOIN above. orderId is
        -- the primary key, so this JOIN condition matches at most one row
        -- per table (NULL, i.e. no match, when there's no running order -
        -- same as the original subqueries each returning NULL). orderId
        -- DESC is an explicit tiebreaker for the (practically never
        -- happening) case of two Running orders on the same table with
        -- identical createdAt, which the original ORDER BY createdAt DESC
        -- LIMIT 1 did not explicitly guarantee either.

        SELECT o2.orderId

        FROM orders o2

        WHERE

            o2.tableId = tables.tableId

            AND o2.status = 'Running'

        ORDER BY o2.createdAt DESC, o2.orderId DESC

        LIMIT 1

    )

 WHERE

    tables.restaurantId = ?

 ORDER BY tableNumber ASC";

$stmt =
    $conn->prepare($sql);

$stmt->bind_param(
    "i",
    $restaurant_id
);

$stmt->execute();

$result = $stmt->get_result();

$tables = [];

while ($row = $result->fetch_assoc()) {
    $tables[] = $row;
}

$pending_sql = "

SELECT

    o.orderId,

    o.tableId,

    t.tableNumber,

    o.customerName,

    COALESCE(SUM(oi.quantity),0) AS totalQuantity,

    COUNT(DISTINCT oi.itemId) AS totalMenuItems,

    o.createdAt

FROM orders o

INNER JOIN tables t

    ON t.tableId = o.tableId

LEFT JOIN order_items oi

    ON oi.orderId = o.orderId

WHERE

    o.restaurantId = ?

    AND o.status = 'PendingApproval'

GROUP BY

    o.orderId,

    o.tableId,

    t.tableNumber,

    o.customerName,

    o.createdAt

ORDER BY

    o.createdAt ASC";

$pending_stmt = $conn->prepare($pending_sql);

$pending_stmt->bind_param(

    "i",

    $restaurant_id

);

$pending_stmt->execute();

$pending_result = $pending_stmt->get_result();

$pendingOrders = [];

while ($row = $pending_result->fetch_assoc()) {

    $pendingOrders[] = $row;

}

echo json_encode([

    "status" => true,

    "data" => $tables,

    "pendingCustomerOrders" => $pendingOrders

]);

$conn->close();

