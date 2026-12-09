<?php

header("Content-Type: application/json");
require_once "db.php";
require_once "auth.php";
require_once "image_upload.php";
$authUser = requireAuth(["Admin"]);

$name = isset($_POST['name']) ? $_POST['name'] : '';
$category =
    isset($_POST['category'])
        ? intval($_POST['category'])
        : 0;

$dineInPrice =
    $_POST['dineinPrice'] ?? null;

$takeawayPrice =
    $_POST['takeawayPrice'] ?? null;
	
$restaurant_id = $authUser["restaurantId"];

$dineinPriceH =
    $_POST['dineinPriceH']
        ?? null;

$takeawayPriceH =
    $_POST['takeawayPriceH']
        ?? null;
	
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

// Stock unit only applies to Raw Material items; stock quantity itself
// starts at 0 and is set afterwards via the Stock Management screen
// (update_stock.php), not on creation.
$stockUnit = $itemType === "R" ? trim($_POST['unit'] ?? '') : null;
$stockUnit = $stockUnit === '' ? null : $stockUnit;
$currentStock = $itemType === "R" ? 0 : null;

// Server-side validation (fix M1 / RMS-013): a blank name, a negative or
// non-numeric price, an out-of-range tax, or a priced item with no price at
// all used to be stored verbatim and silently corrupted later bills.
$menuError = null;
if (trim($name) === "") {
    $menuError = "Item name is required.";
}
foreach ([$dineInPrice, $dineinPriceH, $takeawayPrice, $takeawayPriceH] as $priceValue) {
    if ($priceValue !== null && (!is_numeric($priceValue) || floatval($priceValue) < 0)) {
        $menuError = "Prices must be a number of zero or more.";
    }
}
if ($taxPer !== null && ($taxPer < 0 || $taxPer > 100)) {
    $menuError = "Tax % must be between 0 and 100.";
}
if ($itemType !== "R" && $dineInPrice === null && $takeawayPrice === null) {
    $menuError = "At least one price is required.";
}
if ($menuError !== null) {
    echo json_encode(["status" => false, "message" => $menuError]);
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
    // 🔍 Check if category exists
    $checkStmt = $conn->prepare(

        "SELECT categId

         FROM menu_categories

    	WHERE

    		categId = ?

    		AND restaurantId = ?"
    );

    $checkStmt->bind_param(
        "ii",
        $category,
        $restaurant_id
    );

    $checkStmt->execute();
    $result = $checkStmt->get_result();

    if ($result->num_rows == 0) {
        echo json_encode([
            "status" => false,
            "message" => "Category does not exist"
        ]);
        exit;
    }
}

// Validated, type-checked image upload (fix C3). Rejects anything that
// isn't a real JPG/PNG/WebP within the size limit; stores under a safe
// server-generated name.
try {
    $imagePath = saveUploadedMenuImage($_FILES['image'] ?? null);
} catch (ImageUploadException $e) {
    echo json_encode([
        "status" => false,
        "message" => $e->getMessage()
    ]);
    exit;
}

$stmt = $conn->prepare(

    "INSERT INTO menu_items (

        restaurantId,

        itemName,

        category,

        dineinPrice,

		dineinPriceH,
        
		takeawayPrice,
				
		takeawayPriceH,

        image,

        discount,

        isNonVeg,

        TaxPer,

        itemType,

        currentStock,

        stockUnit

    )

    VALUES (

        ?,

        ?,

        ?,

        ?,

        ?,

        ?,

		?,

		?,

        ?,

        ?,

        ?,

        ?,

        ?,

        ?

    )"
);

$stmt->bind_param(

    "isiddddsiidsds",

    $restaurant_id,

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

    $currentStock,

    $stockUnit
);
$stmt->execute();

echo json_encode([
    "status" => true,
    "message" => "Item added successfully"
]);

$conn->close();