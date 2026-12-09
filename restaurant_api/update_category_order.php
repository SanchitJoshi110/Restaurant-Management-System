<?php

header("Content-Type: application/json");
require_once "db.php";
require_once "auth.php";
$authUser = requireAuth(["Admin"]);

$data = json_decode(file_get_contents("php://input"), true);

$categories = $data['categories'] ?? null;
$restaurant_id = $authUser["restaurantId"];

if (
    !$categories ||
    !is_array($categories) ||
    empty($categories)
) {
    echo json_encode([
        "status" => false,
        "message" => "Invalid input"
    ]);
    exit;
}

$conn->begin_transaction();

try {

    $stmt = $conn->prepare(
        "UPDATE menu_categories
         SET displayOrder = ?
         WHERE categId = ?
         AND restaurantId = ?"
    );

    foreach ($categories as $category) {

        $id = $category['categId'] ?? null;
        $order = $category['displayOrder'] ?? null;

        if (!$id || !$order) {
            throw new Exception("Invalid category entry");
        }

        $stmt->bind_param(
            "iii",
            $order,
            $id,
            $restaurant_id
        );

        if (!$stmt->execute()) {
            throw new Exception(
                "Failed to update category order: " . $stmt->error
            );
        }
    }

    $stmt->close();

    $conn->commit();

    echo json_encode([
        "status" => true,
        "message" => "Updated successfully"
    ]);

} catch (Exception $e) {

    $conn->rollback();

    apiError($e->getMessage());
}

$conn->close();
