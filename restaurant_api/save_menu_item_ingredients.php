<?php

header("Content-Type: application/json");
require_once "db.php";
require_once "auth.php";
$authUser = requireAuth(["Admin", "Cashier"]);

$restaurantId = $authUser["restaurantId"];

$data = json_decode(file_get_contents("php://input"), true);

$itemId = intval($data["itemId"] ?? 0);
$ingredients = $data["ingredients"] ?? [];

if ($itemId <= 0) {
    echo json_encode([
        "status" => false,
        "message" => "Item ID is required"
    ]);
    exit;
}

// Confirm the finished-goods item belongs to this restaurant.
$itemStmt = $conn->prepare(
    "SELECT itemId
     FROM menu_items
     WHERE itemId = ? AND restaurantId = ?"
);
$itemStmt->bind_param("ii", $itemId, $restaurantId);
$itemStmt->execute();

if ($itemStmt->get_result()->num_rows === 0) {
    $itemStmt->close();

    echo json_encode([
        "status" => false,
        "message" => "Item not found"
    ]);
    exit;
}

$itemStmt->close();

$conn->begin_transaction();

try {

    $deleteStmt = $conn->prepare(
        "DELETE FROM subitems WHERE itemId = ?"
    );
    $deleteStmt->bind_param("i", $itemId);

    if (!$deleteStmt->execute()) {
        throw new Exception("Failed to clear existing recipe: " . $deleteStmt->error);
    }

    $deleteStmt->close();

    if (!empty($ingredients)) {

        // Every raw material referenced must belong to this restaurant and
        // actually be an 'R' item - checked one at a time (recipes are
        // short lists, this isn't a hot polling path) so a bad/foreign
        // rawItemId can't be smuggled in.
        $checkRawStmt = $conn->prepare(
            "SELECT itemId
             FROM menu_items
             WHERE itemId = ? AND restaurantId = ? AND itemType = 'R'"
        );

        $insertStmt = $conn->prepare(
            "INSERT INTO subitems (itemId, rawItemId, quantity, unit)
             VALUES (?, ?, ?, ?)"
        );

        foreach ($ingredients as $ingredient) {

            $rawItemId = intval($ingredient["rawItemId"] ?? 0);
            $quantity = floatval($ingredient["quantity"] ?? 0);
            $unit = trim($ingredient["unit"] ?? "");

            if ($rawItemId <= 0 || $quantity <= 0 || $unit === "") {
                throw new Exception("Invalid ingredient row");
            }

            $checkRawStmt->bind_param("ii", $rawItemId, $restaurantId);
            $checkRawStmt->execute();

            if ($checkRawStmt->get_result()->num_rows === 0) {
                throw new Exception("Raw material not found: $rawItemId");
            }

            $insertStmt->bind_param(
                "iids",
                $itemId,
                $rawItemId,
                $quantity,
                $unit
            );

            if (!$insertStmt->execute()) {
                throw new Exception("Failed to save ingredient: " . $insertStmt->error);
            }
        }

        $checkRawStmt->close();
        $insertStmt->close();
    }

    $conn->commit();

    echo json_encode([
        "status" => true,
        "message" => "Recipe saved successfully"
    ]);

} catch (Exception $e) {

    $conn->rollback();
    apiError($e->getMessage());
}

$conn->close();
