<?php

header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");

require_once "db.php";
require_once "auth.php";
require_once "image_upload.php";
$authUser = requireAuth(["Admin"]);

$id = $_POST['id'] ?? '';

$name = trim($_POST['name'] ?? '');

$category =
    intval($_POST['category'] ?? 0);

$dineInPrice =
    trim($_POST['dineinPrice'] ?? '');

$takeawayPrice =
    trim($_POST['takeawayPrice'] ?? '');
	
$restaurant_id = $authUser["restaurantId"];

$dineinPriceH =
    trim(
        $_POST['dineinPriceH']
        ?? ''
    );

$takeawayPriceH =
    trim(
        $_POST['takeawayPriceH']
        ?? ''
    );

if ($dineInPrice === '') {
    $dineInPrice = null;
}

if ($takeawayPrice === '') {
    $takeawayPrice = null;
}

if ($dineinPriceH === '') {
    $dineinPriceH = null;
}

if ($takeawayPriceH === '') {
    $takeawayPriceH = null;
}

$discount =
    isset($_POST['discount'])
        ? intval($_POST['discount'])
        : 1;

$isNonVeg =
    isset($_POST['isNonVeg'])
        ? intval($_POST['isNonVeg'])
        : 0;

$taxPer = trim($_POST['taxPer'] ?? '');
$taxPer = $taxPer === '' ? null : floatval($taxPer);

// 'R' (Raw Material) items are stock-only ingredients used by Stock
// Management's recipes - they're excluded from the waiter/customer
// ordering menu (see get_menu.php). 'F' (Finished Goods) is the default
// for any caller that doesn't send it, so existing items keep behaving
// exactly as before.
$itemType = trim($_POST['itemType'] ?? '');
if (!in_array($itemType, ["R", "F"], true)) {
    $itemType = "F";
}

// Stock unit only applies to Raw Material items. Stock quantity itself is
// never touched here - it's only changed via the Stock Management screen
// (update_stock.php), so editing a raw material's name/unit can't
// accidentally wipe its tracked quantity.
$stockUnit = $itemType === "R" ? trim($_POST['unit'] ?? '') : null;
$stockUnit = $stockUnit === '' ? null : $stockUnit;

if (
    empty($id) ||
    empty($name) ||
    ($itemType !== "R" && empty($category))
) {

    echo json_encode([
        "status" => false,
        "message" =>
            "Required fields missing"
    ]);

    exit;
}

if (
    $itemType !== "R" &&
    empty($dineInPrice) &&
    empty($takeawayPrice)
) {

    echo json_encode([
        "status" => false,
        "message" =>
            "At least one price required"
    ]);

    exit;
}

// Reject negative/non-numeric prices and an out-of-range tax (fix M1 /
// RMS-013), same rules as add_menu_item.php.
foreach ([$dineInPrice, $dineinPriceH, $takeawayPrice, $takeawayPriceH] as $priceValue) {
    if ($priceValue !== null && (!is_numeric($priceValue) || floatval($priceValue) < 0)) {
        echo json_encode([
            "status" => false,
            "message" => "Prices must be a number of zero or more."
        ]);
        exit;
    }
}
if ($taxPer !== null && ($taxPer < 0 || $taxPer > 100)) {
    echo json_encode([
        "status" => false,
        "message" => "Tax % must be between 0 and 100."
    ]);
    exit;
}

// The item must actually belong to this restaurant - otherwise the update
// matches no rows but the endpoint used to still report success (fix L5 /
// RMS-025). Now it returns an honest "not found".
$ownStmt = $conn->prepare(
    "SELECT itemId FROM menu_items WHERE itemId = ? AND restaurantId = ?"
);
$ownStmt->bind_param("ii", $id, $restaurant_id);
$ownStmt->execute();
$ownsItem = $ownStmt->get_result()->fetch_assoc();
$ownStmt->close();

if (!$ownsItem) {
    echo json_encode([
        "status" => false,
        "message" => "Item not found."
    ]);
    exit;
}

if ($itemType === "R") {
    // Raw Material items have no user-facing category - they're filed
    // under a per-restaurant "Raw Materials" bucket automatically so the
    // existing NOT NULL category foreign key still holds without asking
    // the admin to pick one for a stock-only item.
    $rawCategoryStmt = $conn->prepare(
        "SELECT categId FROM menu_categories
         WHERE restaurantId = ? AND categName = 'Raw Materials'"
    );
    $rawCategoryStmt->bind_param("i", $restaurant_id);
    $rawCategoryStmt->execute();
    $rawCategoryRow = $rawCategoryStmt->get_result()->fetch_assoc();
    $rawCategoryStmt->close();

    if ($rawCategoryRow) {
        $category = (int)$rawCategoryRow["categId"];
    } else {
        $insertCategoryStmt = $conn->prepare(
            "INSERT INTO menu_categories (categName, displayOrder, restaurantId)
             VALUES ('Raw Materials', 0, ?)"
        );
        $insertCategoryStmt->bind_param("i", $restaurant_id);
        $insertCategoryStmt->execute();
        $category = $insertCategoryStmt->insert_id;
        $insertCategoryStmt->close();
    }
} else {

    // 🔍 Validate category

    $checkCategory = $conn->prepare(

        "SELECT categId

         FROM menu_categories

    	WHERE

    		categId = ?

    		AND restaurantId = ?"
    );

    $checkCategory->bind_param(

        "ii",

        $category,

        $restaurant_id
    );

    $checkCategory->execute();

    $categoryResult =
        $checkCategory->get_result();

    if ($categoryResult->num_rows == 0) {

        echo json_encode([
            "status" => false,
            "message" =>
                "Category does not exist"
        ]);

        exit;
    }
}

// 📷 IMAGE HANDLING
//
// Validated, type-checked upload (fix C3). A null result means no new image
// was sent, so the existing image is kept (the no-image UPDATE below runs).
try {
    $imagePath = saveUploadedMenuImage($_FILES['image'] ?? null);
} catch (ImageUploadException $e) {
    echo json_encode([
        "status" => false,
        "message" => $e->getMessage()
    ]);
    exit;
}

try {

    // ✏ WITH IMAGE

    if ($imagePath != null) {

        $stmt = $conn->prepare(

            "UPDATE menu_items

             SET
                itemName=?,
                category=?,
                dineinPrice=?,
				dineinPriceH=?,
                takeawayPrice=?,
				takeawayPriceH=?,
                image=?,
                discount=?,
                isNonVeg=?,
                TaxPer=?,
                itemType=?,
                stockUnit=?

             WHERE itemId=?
			 AND restaurantId=?"
        );

		$stmt->bind_param(

			"siddddsiidssii",

			$name,
			$category,

			$dineInPrice,
			$dineinPriceH,
			$takeawayPrice,
			$takeawayPriceH,

			$imagePath,

			$discount,

			$isNonVeg,

			$taxPer,

			$itemType,

			$stockUnit,

			$id,

			$restaurant_id
		);

    }

    // ✏ WITHOUT IMAGE

    else {

        $stmt = $conn->prepare(

            "UPDATE menu_items

             SET
                itemName=?,
                category=?,
                dineinPrice=?,
				dineinPriceH=?,
                takeawayPrice=?,
				takeawayPriceH=?,
                discount=?,
                isNonVeg=?,
                TaxPer=?,
                itemType=?,
                stockUnit=?

             WHERE itemId=?
			 AND restaurantId=?"
        );

		$stmt->bind_param(

			"siddddiidssii",

			$name,
			$category,

			$dineInPrice,
			$dineinPriceH,
			$takeawayPrice,
			$takeawayPriceH,

			$discount,

			$isNonVeg,

			$taxPer,

			$itemType,

			$stockUnit,

			$id,

			$restaurant_id
		);
    }

    $stmt->execute();

    echo json_encode([

        "status" => true,

        "message" =>
            "Menu item updated successfully"
    ]);

} catch (Exception $e) {

    apiError($e->getMessage());
}

$conn->close();