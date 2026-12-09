<?php

header("Content-Type: application/json");
require_once "db.php";
require_once "auth.php";
// Cashier is also allowed - the billing screen needs upiId to build the
// UPI payment QR (see lib/widgets/dialogs/upi_payment_dialog.dart). The
// rest of this restaurant's profile isn't sensitive beyond what a cashier
// already prints on every bill (GST No., address, etc.).
$authUser = requireAuth(["Admin", "Cashier"]);

$restaurantId = $authUser["restaurantId"];

$stmt = $conn->prepare(
    "SELECT *
     FROM restaurants
     WHERE restaurantId = ?"
);

$stmt->bind_param("i", $restaurantId);
$stmt->execute();

$restaurant = $stmt->get_result()->fetch_assoc();

$stmt->close();

if (!$restaurant) {
    echo json_encode([
        "status" => false,
        "message" => "Restaurant not found."
    ]);
    exit;
}

echo json_encode([
    "status" => true,
    "data" => $restaurant
]);

$conn->close();
