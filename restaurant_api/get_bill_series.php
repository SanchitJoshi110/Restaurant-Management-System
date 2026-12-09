<?php

header("Content-Type: application/json");

include "db.php";
require_once "auth.php";
$authUser = requireAuth(["Cashier", "Admin"]);

$restaurant_id = $authUser["restaurantId"];

$stmt = $conn->prepare("
    SELECT
        seriesId,
        seriesName
    FROM bill_series
    WHERE restaurantId = ?
    ORDER BY seriesName
");

$stmt->bind_param("i", $restaurant_id);

$stmt->execute();

$result = $stmt->get_result();

$data = [];

while ($row = $result->fetch_assoc()) {

    $data[] = $row;
}

echo json_encode([
    "status" => true,
    "data" => $data
]);

$stmt->close();

$conn->close();