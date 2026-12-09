<?php

header("Content-Type: application/json");
require_once "db.php";
require_once "auth.php";
$authUser = requireAuth(["Admin", "Cashier"]);

$restaurantId = $authUser["restaurantId"];

$data = json_decode(file_get_contents("php://input"), true);
$updates = $data["items"] ?? [];

if (empty($updates)) {
    echo json_encode([
        "status" => false,
        "message" => "No items to update"
    ]);
    exit;
}

$conn->begin_transaction();

try {

    // Only Raw Material rows belonging to this restaurant can have their
    // stock changed - the itemType/restaurantId guard on every UPDATE
    // keeps a stray/foreign itemId from touching stock it shouldn't.
    $stmt = $conn->prepare(
        "UPDATE menu_items
         SET currentStock = ?
         WHERE itemId = ? AND restaurantId = ? AND itemType = 'R'"
    );

    foreach ($updates as $update) {
        $itemId = intval($update["itemId"] ?? 0);
        $currentStock = floatval($update["currentStock"] ?? 0);

        if ($itemId <= 0 || $currentStock < 0) {
            throw new Exception("Invalid stock update row");
        }

        $stmt->bind_param("dii", $currentStock, $itemId, $restaurantId);

        if (!$stmt->execute()) {
            throw new Exception("Failed to update stock: " . $stmt->error);
        }
    }

    $stmt->close();

    $conn->commit();

    echo json_encode([
        "status" => true,
        "message" => "Stock updated successfully"
    ]);

} catch (Exception $e) {
    $conn->rollback();
    apiError($e->getMessage());
}

$conn->close();
