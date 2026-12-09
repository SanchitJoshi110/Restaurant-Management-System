<?php

header("Content-Type: application/json");
require_once "db.php";
require_once "auth.php";
require_once "trusted_time.php";
$authUser = requireAuth(["Admin", "Cashier"]);

$restaurantId = $authUser["restaurantId"];

$data = json_decode(file_get_contents("php://input"), true);

$itemId = intval($data["itemId"] ?? 0);
$quantity = floatval($data["quantity"] ?? 0);

// The stock DateTime always comes from the server's own trusted clock,
// never the device's - a client-sent clientDateTime used to be trusted
// verbatim here, which is exactly the tampering loophole this project no
// longer allows anywhere.
$stockTimestamp = trustedNowString();

if ($itemId <= 0 || $quantity <= 0) {
    echo json_encode([
        "status" => false,
        "message" => "Item and a positive quantity are required"
    ]);
    exit;
}

$conn->begin_transaction();

try {

    // Confirm the item belongs to this restaurant and is actually a Raw
    // Material before letting stock be added to it.
    $itemStmt = $conn->prepare(
        "SELECT itemName, currentStock
         FROM menu_items
         WHERE itemId = ? AND restaurantId = ? AND itemType = 'R'"
    );
    $itemStmt->bind_param("ii", $itemId, $restaurantId);
    $itemStmt->execute();
    $item = $itemStmt->get_result()->fetch_assoc();
    $itemStmt->close();

    if (!$item) {
        throw new Exception("Raw material not found");
    }

    // Purchase (stock-in) documents never get a billMain header row -
    // unlike a Sale, there's no invoice/GST numbering sequence involved,
    // so giving each purchase a synthetic billMain row would corrupt that
    // sequence and every revenue report that scans billMain. Instead this
    // row's own billDetailId doubles as its DocId (self-referential) -
    // DocId is still its own real column, just set to match this specific
    // row's id right after the insert, since MySQL can't reference its
    // own about-to-be-generated AUTO_INCREMENT value within one INSERT.
    $insertStmt = $conn->prepare(
        "INSERT INTO billDetail (DocType, DocId, itemId, itemName, quantity, DateTime)
         VALUES ('Purchase', 0, ?, ?, ?, ?)"
    );
    $insertStmt->bind_param(
        "isds",
        $itemId,
        $item["itemName"],
        $quantity,
        $stockTimestamp
    );
    $insertStmt->execute();
    $billDetailId = $conn->insert_id;
    $insertStmt->close();

    $fixDocIdStmt = $conn->prepare(
        "UPDATE billDetail SET DocId = ? WHERE billDetailId = ?"
    );
    $fixDocIdStmt->bind_param("ii", $billDetailId, $billDetailId);
    $fixDocIdStmt->execute();
    $fixDocIdStmt->close();

    $newStock = floatval($item["currentStock"] ?? 0) + $quantity;

    $stockStmt = $conn->prepare(
        "UPDATE menu_items
         SET currentStock = COALESCE(currentStock, 0) + ?
         WHERE itemId = ? AND restaurantId = ? AND itemType = 'R'"
    );
    $stockStmt->bind_param("dii", $quantity, $itemId, $restaurantId);
    $stockStmt->execute();
    $stockStmt->close();

    $conn->commit();

    echo json_encode([
        "status" => true,
        "message" => "Stock added successfully",
        "DocId" => $billDetailId,
        "newStock" => $newStock
    ]);

} catch (Exception $e) {
    $conn->rollback();
    apiError($e->getMessage());
}

$conn->close();
