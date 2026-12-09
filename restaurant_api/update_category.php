<?php

header("Content-Type: application/json");
require_once "db.php";
require_once "auth.php";
$authUser = requireAuth(["Admin"]);

$data = json_decode(file_get_contents("php://input"), true);

$id = $data['id'] ?? null;
$newName = trim($data['name'] ?? '');
$restaurant_id = $authUser["restaurantId"];

if (
    !$id ||
    !$newName
) {
    echo json_encode([
        "status" => false,
        "message" => "Invalid input"
    ]);
    exit;
}

// 🔍 Get old category name
$getOld = $conn->prepare("SELECT categName FROM menu_categories WHERE categId=?  AND restaurantId=?");
$getOld->bind_param(
    "ii",
    $id,
    $restaurant_id
);
$getOld->execute();
$result = $getOld->get_result();

if ($result->num_rows == 0) {
    echo json_encode([
        "status" => false,
        "message" => "Category not found"
    ]);
    exit;
}

$row = $result->fetch_assoc();
$oldName = $row['categName'];

// 🔁 Start transaction
$conn->begin_transaction();

try {

    // 1️⃣ Update category table
    $stmt1 = $conn->prepare(
        "UPDATE menu_categories SET categName=? WHERE categId=? AND restaurantId=?"
    );
    $stmt1->bind_param("sii", $newName, $id, $restaurant_id);
    $stmt1->execute();

    // 2️⃣ Update all menu items
    $stmt2 = $conn->prepare(
        "UPDATE menu_items SET category=? WHERE category=? AND restaurantId=?"
    );
    $stmt2->bind_param(
		"ssi",
		$newName,
		$oldName,
		$restaurant_id
	);
    $stmt2->execute();

    $conn->commit();

    echo json_encode([
        "status" => true,
        "message" => "Category updated successfully"
    ]);

} catch (Exception $e) {

    $conn->rollback();

    apiError($e->getMessage());
}

$conn->close();