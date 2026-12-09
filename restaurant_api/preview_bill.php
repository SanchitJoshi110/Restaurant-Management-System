<?php

header("Content-Type: application/json");

require_once "db.php";
require_once "auth.php";
require_once "bill_calculations.php";
$authUser = requireAuth(["Cashier", "Admin"]);

// Read-only dry run of generate_bill.php's totals calculation, so the
// cashier can see the GST/VAT/CGST/SGST/round-off breakdown before the
// bill actually exists. Nothing is written to the database here.

$data = json_decode(file_get_contents("php://input"), true);

$orderIds = $data["orderIds"] ?? [];
$discountPercent = floatval($data["discountPercent"] ?? 0);
$restaurantId = $authUser["restaurantId"];

if (empty($orderIds)) {

    echo json_encode([
        "status" => false,
        "message" => "Invalid request"
    ]);

    exit;
}

// Discount must be a sane percentage (fix H4 / RMS-008).
if ($discountPercent < 0 || $discountPercent > 100) {
    echo json_encode([
        "status" => false,
        "message" => "Discount must be between 0 and 100 percent."
    ]);
    exit;
}

// Every order must belong to the caller's restaurant (fix H3 / RMS-007) -
// a cashier must not be able to preview another restaurant's order totals.
$uniqueOrderIds = array_values(array_unique(array_map("intval", $orderIds)));
$ownPlaceholders = implode(",", array_fill(0, count($uniqueOrderIds), "?"));
$ownStmt = $conn->prepare(
    "SELECT COUNT(*) AS c FROM orders
     WHERE orderId IN ($ownPlaceholders) AND restaurantId = ?"
);
$ownTypes = str_repeat("i", count($uniqueOrderIds)) . "i";
$ownParams = array_merge($uniqueOrderIds, [$restaurantId]);
$ownStmt->bind_param($ownTypes, ...$ownParams);
$ownStmt->execute();
$ownCount = (int)$ownStmt->get_result()->fetch_assoc()["c"];
$ownStmt->close();

if ($ownCount !== count($uniqueOrderIds)) {
    echo json_encode([
        "status" => false,
        "message" => "Invalid order"
    ]);
    exit;
}

try {

    $totals = calculateBillTotals($conn, $orderIds, $discountPercent);

    echo json_encode([

        "status" => true,

        "discountableAmt" => $totals["discountableAmt"],
        "nonDiscountableAmt" => $totals["nonDiscountableAmt"],
        "discountAmt" => $totals["discountAmt"],
        "netAmt" => $totals["netAmt"],
        "gstPer" => $totals["gstPer"],
        "gstAmt" => $totals["gstAmt"],
        "cgstRate" => $totals["cgstRate"],
        "cgstAmt" => $totals["cgstAmt"],
        "sgstRate" => $totals["sgstRate"],
        "sgstAmt" => $totals["sgstAmt"],
        "assAmtGST" => $totals["assAmtGST"],
        "vatPer" => $totals["vatPer"],
        "vatAmt" => $totals["vatAmt"],
        "surAmt" => $totals["surAmt"],
        "assAmtVAT" => $totals["assAmtVAT"],
        "roAmt" => $totals["roAmt"],
        "billAmt" => $totals["billAmt"],
    ]);

} catch (Exception $e) {

    apiError($e->getMessage());
}

$conn->close();
