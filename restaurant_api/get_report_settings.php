<?php

header("Content-Type: application/json");

include "db.php";
require_once "auth.php";
$authUser = requireAuth(["Admin", "Cashier"]);

$restaurantId = $authUser["restaurantId"];

$stmt = $conn->prepare(

    "SELECT
		styleId,
		restaurantId,
		`key`,
		label,
		type,
		options,
		value
     FROM reportsettings
     WHERE restaurantId = ?
     ORDER BY styleId"

);

$stmt->bind_param(

    "i",

    $restaurantId

);

$stmt->execute();

$result = $stmt->get_result();

$settings = [];

while($row = $result->fetch_assoc())
{

    $settings[] = $row;

}

echo json_encode([

    "status"=>true,

    "data"=>$settings

]);

$stmt->close();

$conn->close();