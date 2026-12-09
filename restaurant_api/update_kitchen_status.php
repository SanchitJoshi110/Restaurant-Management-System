<?php

header("Content-Type: application/json");

require_once "db.php";
require_once "auth.php";
$authUser = requireAuth(["Chef", "Admin"]);

$rawData =
    file_get_contents("php://input");

$data =
    json_decode($rawData, true);

if (!$data) {
    $data = $_POST;
}

// ✅ NOW USING table_id

$tableId =
    $data['tableId'] ?? null;

$status =
    $data['status'] ?? '';

$restaurant_id = $authUser["restaurantId"];

if (
    !$tableId
    || !$status
) {

    echo json_encode([

        "status" => false,

        "message" => "Invalid input"
    ]);

    exit;
}

// Only the known kitchen states are accepted (fix M2 / RMS-014) - an
// arbitrary string used to be stored as the kitchen status.
if (!in_array($status, ["NEW", "PREPARING", "READY"], true)) {

    echo json_encode([
        "status" => false,
        "message" => "Invalid kitchen status."
    ]);

    exit;
}

// ✅ UPDATE ALL RUNNING ORDERS OF TABLE

$stmt = $conn->prepare(

    "UPDATE orders

     SET kitchenStatus=?

     WHERE
        tableId=?
        AND status='Running'
		AND restaurantId=?"
);

$stmt->bind_param(
    "sii",
    $status,
    $tableId,
    $restaurant_id
);

$stmt->execute();

echo json_encode([

    "status" => true,

    "affected_rows" =>
        $stmt->affected_rows,

    "restaurantId" =>
        $restaurant_id,

    "tableId" =>
        $tableId,
]);
exit;

$conn->close();