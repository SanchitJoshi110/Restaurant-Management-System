<?php

header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");

require_once "db.php";

$data = json_decode(
    file_get_contents("php://input"),
    true
);

$restaurantId = intval($data["restaurantId"] ?? 0);

if ($restaurantId <= 0) {

    echo json_encode([
        "status" => false,
        "message" => "Restaurant ID required"
    ]);

    exit;
}

$stmt = $conn->prepare(

    "SELECT
        tableId,
        tableNumber
     FROM tables
     WHERE restaurantId = ?
     AND status = 'Free'
     ORDER BY tableNumber"

);

$stmt->bind_param("i", $restaurantId);

$stmt->execute();

$result = $stmt->get_result();

$tables = [];

while ($row = $result->fetch_assoc()) {

    $tables[] = $row;

}

echo json_encode([

    "status" => true,

    "data" => $tables

]);

$stmt->close();

$conn->close();