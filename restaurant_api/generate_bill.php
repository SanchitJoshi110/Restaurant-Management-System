<?php

header("Content-Type: application/json");

include "db.php";
require_once "auth.php";
require_once "bill_calculations.php";
require_once "trusted_time.php";
$authUser = requireAuth(["Cashier", "Admin"]);

$data = json_decode(file_get_contents("php://input"), true);

$orderIds = $data["orderIds"] ?? [];
$restaurantId = $authUser["restaurantId"];
$userId = $authUser["userId"];
$seriesId = $data["seriesId"] ?? null;
$paymentMethod = $data["paymentMethod"] ?? "";
$customerName = $data["customerName"] ?? null;
$customerPhone = $data["customerPhone"] ?? null;
$discountPercent = floatval($data["discountPercent"] ?? 0);

// billDate is the deliberate, password-gated "invoice business date"
// override in bill_preview_scree.dart (e.g. backdating a late-night bill
// to the previous business day) - a real feature, not a clock the client
// can quietly tamper with, so it's still accepted from the client.
// Everything else - every actual bill/bill-detail row timestamp, used for
// ordering and stock consumption - always comes from the server's own
// trusted clock and never a client-sent value; a cashier's device clock
// used to be trusted directly for those, which was exactly the kind of
// tampering loophole (backdating stock/timestamp records) this project no
// longer allows.
$billDate = $data["billDate"] ?? trustedNowString("Y-m-d");
$billTimestamp = trustedNowString();

if (
    empty($orderIds) ||
    empty($restaurantId) ||
    empty($seriesId)
) {

    echo json_encode([
        "status" => false,
        "message" => "Invalid request"
    ]);

    exit;
}

// Discount must be a sane percentage (fix H4 / RMS-008) - a negative or
// above-100 value previously produced a negative/garbage bill total.
if ($discountPercent < 0 || $discountPercent > 100) {
    echo json_encode([
        "status" => false,
        "message" => "Discount must be between 0 and 100 percent."
    ]);
    exit;
}

// A bill must record how it was paid (fix M7 / RMS-019) - an empty payment
// method broke cash/card/UPI reconciliation in the reports.
if (trim($paymentMethod) === "") {
    echo json_encode([
        "status" => false,
        "message" => "Payment method is required."
    ]);
    exit;
}

// The invoice business date may be back-dated (a password-gated feature), but
// must never be in the future (fix M7 / RMS-019) - a future date distorted
// every date-range report.
if ($billDate > trustedNowString("Y-m-d")) {
    echo json_encode([
        "status" => false,
        "message" => "Bill date cannot be in the future."
    ]);
    exit;
}

$conn->begin_transaction();

try {

    /*
     * LOCK & VALIDATE THE ORDERS BEING BILLED (fix C2 / RMS-002)
     *
     * Lock every order row up-front and confirm each one exists, belongs to
     * this restaurant, and is still 'Running'. This does two things:
     *   - Concurrency: two simultaneous "Generate Bill" taps for the same
     *     order can no longer each create a bill. The first request locks the
     *     rows and flips them to 'Completed' on commit; the second waits for
     *     the lock, then sees the order is no longer 'Running' and aborts - so
     *     exactly one bill is ever produced.
     *   - Isolation: a foreign or non-existent orderId (another restaurant's
     *     order, or one slipped into a multi-order request) is rejected before
     *     any bill row is written.
     */

    $uniqueOrderIds = array_values(array_unique(array_map("intval", $orderIds)));

    $orderPlaceholders = implode(",", array_fill(0, count($uniqueOrderIds), "?"));

    $lockStmt = $conn->prepare("
        SELECT orderId, status, tableId
        FROM orders
        WHERE orderId IN ($orderPlaceholders)
          AND restaurantId = ?
        FOR UPDATE
    ");

    if (!$lockStmt) {
        throw new Exception("Prepare failed: " . $conn->error);
    }

    $lockTypes = str_repeat("i", count($uniqueOrderIds)) . "i";
    $lockParams = array_merge($uniqueOrderIds, [$restaurantId]);
    $lockStmt->bind_param($lockTypes, ...$lockParams);
    $lockStmt->execute();

    $lockedStatusById = [];
    $billedTableIds = [];
    $lockResult = $lockStmt->get_result();
    while ($lockedRow = $lockResult->fetch_assoc()) {
        $lockedStatusById[(int)$lockedRow["orderId"]] = $lockedRow["status"];
        if ($lockedRow["tableId"] !== null) {
            $billedTableIds[(int)$lockedRow["tableId"]] = true;
        }
    }
    $lockStmt->close();

    foreach ($uniqueOrderIds as $lockedOrderId) {
        if (!isset($lockedStatusById[$lockedOrderId])) {
            throw new Exception("Invalid order");
        }
        if ($lockedStatusById[$lockedOrderId] !== "Running") {
            throw new Exception("This order has already been billed.");
        }
    }

    // Every table that had an order on this bill must be freed, not just the
    // first one (fix H6 / RMS-010).
    $billedTableIds = array_keys($billedTableIds);

    /*
     * GET SERIES NAME
     *
     * Locked with FOR UPDATE so the "next bill number" (MAX(billNo)+1 below)
     * is allocated one request at a time per series - two cashiers billing
     * different tables at the same instant can no longer compute the same
     * next number and collide on the unique (restaurant, series, billNo) key.
     */

    $stmt = $conn->prepare("
        SELECT seriesName
        FROM bill_series
        WHERE seriesId = ?
        AND restaurantId = ?
        FOR UPDATE
    ");

    if (!$stmt) {
        throw new Exception(
            "Prepare failed: " . $conn->error
        );
    }

    $stmt->bind_param(
        "ii",
        $seriesId,
        $restaurantId
    );

    if (!$stmt->execute()) {
        throw new Exception(
            "Failed to load bill series: " . $stmt->error
        );
    }

    $result = $stmt->get_result();

    if ($result->num_rows == 0) {

        throw new Exception(
            "Invalid bill series"
        );
    }

    $seriesName =
        $result->fetch_assoc()["seriesName"];

    $stmt->close();

    /*
     * GET TABLE ID
     */

    $firstOrderId =
        $orderIds[0];

    $stmt = $conn->prepare("
        SELECT tableId
        FROM orders
        WHERE orderId = ?
        AND restaurantId = ?
    ");

    if (!$stmt) {
        throw new Exception(
            "Prepare failed: " . $conn->error
        );
    }

    $stmt->bind_param(
        "ii",
        $firstOrderId,
        $restaurantId
    );

    if (!$stmt->execute()) {
        throw new Exception(
            "Failed to find table for this order: " . $stmt->error
        );
    }

    $result = $stmt->get_result();

    if ($result->num_rows == 0) {

        throw new Exception(
            "Invalid order"
        );
    }

    $tableId =
        $result->fetch_assoc()["tableId"];

    $stmt->close();

    /*
     * GATHER ORDER ITEMS + COMPUTE DISCOUNT/TAX SPLIT
     *
     * Eligibility (menu_items.discount) and totals are computed here from
     * order_items/menu_items rather than trusted from the client, since
     * this determines the amount actually charged. Shared with
     * preview_bill.php so the cashier's pre-generation preview can never
     * drift from what actually gets saved.
     */

    $totals = calculateBillTotals($conn, $orderIds, $discountPercent);

    $allItems = $totals["allItems"];
    $discountableAmt = $totals["discountableAmt"];
    $nonDiscountableAmt = $totals["nonDiscountableAmt"];
    $discountAmt = $totals["discountAmt"];
    $netAmt = $totals["netAmt"];
    $gstPer = $totals["gstPer"];
    $gstAmt = $totals["gstAmt"];
    $cgstRate = $totals["cgstRate"];
    $cgstAmt = $totals["cgstAmt"];
    $sgstRate = $totals["sgstRate"];
    $sgstAmt = $totals["sgstAmt"];
    $assAmtGST = $totals["assAmtGST"];
    $vatPer = $totals["vatPer"];
    $vatAmt = $totals["vatAmt"];
    $surAmt = $totals["surAmt"];
    $assAmtVAT = $totals["assAmtVAT"];
    $roAmt = $totals["roAmt"];
    $billAmt = $totals["billAmt"];

    /*
     * GET NEXT BILL NUMBER
     */

    $stmt = $conn->prepare("
        SELECT
            COALESCE(
                MAX(billNo),
                0
            ) + 1 AS next_bill_number

        FROM billMain

        WHERE restaurantId = ?

        AND seriesId = ?
    ");

    if (!$stmt) {
        throw new Exception(
            "Prepare failed: " . $conn->error
        );
    }

    $stmt->bind_param(

        "ii",

        $restaurantId,

        $seriesId
    );

    if (!$stmt->execute()) {
        throw new Exception(
            "Failed to generate next bill number: " . $stmt->error
        );
    }

    $billNumber =
        $stmt->get_result()
            ->fetch_assoc()["next_bill_number"];

    $stmt->close();

    /*
     * INSERT BILL
     */

    $stmt = $conn->prepare("
        INSERT INTO billMain (

            userId,
            restaurantId,
            tableId,
            seriesId,
            billNo,
            NetAmt,
            discountableAmt,
            nonDiscountableAmt,
            discountPercent,
            discountAmt,
            paymentMethod,
            paidAt,
            seriesName,
            customerName,
            customerPhone,
            billDate,
            ROAmt,
            GSTPer,
            GSTAmt,
            VATPer,
            VATAmt,
            AssAmtGST,
            AssAmtVAT,
            CGSTRate,
            CGSTAmt,
            SGSTRate,
            SGSTAmt,
            SurAmt,
            billAmt

        )

        VALUES (
            ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?,
            ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?
        )
    ");

    if (!$stmt) {
        throw new Exception(
            "Prepare failed: " . $conn->error
        );
    }

    $stmt->bind_param(

        "iiiiidddddssssssddddddddddddd",

        $userId,
        $restaurantId,
        $tableId,
        $seriesId,
        $billNumber,
        $netAmt,
        $discountableAmt,
        $nonDiscountableAmt,
        $discountPercent,
        $discountAmt,
        $paymentMethod,
        $billTimestamp,
        $seriesName,
        $customerName,
        $customerPhone,
        $billDate,
        $roAmt,
        $gstPer,
        $gstAmt,
        $vatPer,
        $vatAmt,
        $assAmtGST,
        $assAmtVAT,
        $cgstRate,
        $cgstAmt,
        $sgstRate,
        $sgstAmt,
        $surAmt,
        $billAmt
    );

    if (!$stmt->execute()) {
        throw new Exception(
            "Failed to insert bill: " . $stmt->error
        );
    }

    $docId =
        $conn->insert_id;

    $stmt->close();

    /*
     * INSERT BILL DETAILS (Sale rows)
     */

    // Batched into a single multi-row INSERT instead of one INSERT per
    // item - same columns/values/order as before, just one round-trip.
    // DateTime is the server's trusted time ($billTimestamp) - not the
    // cashier device's own clock, and not MySQL's NOW() either.
    if (!empty($allItems)) {

        $detailValueGroups = [];
        $detailTypes = "";
        $detailParams = [];

        foreach ($allItems as $item) {

            $detailValueGroups[] = "('Sale', ?, ?, ?, ?, ?, ?, ?, ?)";

            $detailTypes .= "iiissdds";

            $detailParams[] = $docId;
            $detailParams[] = $item["orderId"];
            $detailParams[] = $item["itemId"];
            $detailParams[] = $item["itemName"];
            $detailParams[] = $item["portionType"];
            $detailParams[] = $item["price"];
            $detailParams[] = $item["quantity"];
            $detailParams[] = $billTimestamp;
        }

        $detailStmt = $conn->prepare("

            INSERT INTO billDetail (

                DocType,

                DocId,

                orderId,

                itemId,

                itemName,

                portionType,

                price,

                quantity,

                DateTime

            )

            VALUES " . implode(", ", $detailValueGroups) . "
        ");

        $detailStmt->bind_param($detailTypes, ...$detailParams);

        $detailStmt->execute();

        $detailStmt->close();
    }

    /*
     * INSERT RAW MATERIAL CONSUMPTION (RawMaterial rows) + DECREMENT STOCK
     *
     * For every sold item that has a recipe (subitems - see Recipe Editor),
     * record how much of each raw material this bill consumed, and deduct
     * that from the raw material's tracked currentStock. Items with no
     * recipe rows are a no-op, same as before this feature existed.
     */

    foreach ($allItems as $item) {

        $recipeStmt = $conn->prepare("
            SELECT
                s.rawItemId,
                s.quantity AS recipeQty,
                m.itemName AS rawItemName
            FROM subitems s
            JOIN menu_items m ON m.itemId = s.rawItemId
            WHERE s.itemId = ?
        ");

        $recipeStmt->bind_param("i", $item["itemId"]);
        $recipeStmt->execute();
        $recipeResult = $recipeStmt->get_result();

        while ($ingredient = $recipeResult->fetch_assoc()) {

            $consumedQty =
                floatval($ingredient["recipeQty"]) * floatval($item["quantity"]);

            $rawMaterialStmt = $conn->prepare("
                INSERT INTO billDetail (
                    DocType, DocId, orderId, itemId, itemName, quantity, DateTime
                ) VALUES ('RawMaterial', ?, ?, ?, ?, ?, ?)
            ");

            $rawMaterialStmt->bind_param(
                "iiisds",
                $docId,
                $item["orderId"],
                $ingredient["rawItemId"],
                $ingredient["rawItemName"],
                $consumedQty,
                $billTimestamp
            );

            $rawMaterialStmt->execute();
            $rawMaterialStmt->close();

            $stockStmt = $conn->prepare("
                UPDATE menu_items
                SET currentStock = COALESCE(currentStock, 0) - ?
                WHERE itemId = ? AND restaurantId = ? AND itemType = 'R'
            ");

            $stockStmt->bind_param(
                "dii",
                $consumedQty,
                $ingredient["rawItemId"],
                $restaurantId
            );

            $stockStmt->execute();
            $stockStmt->close();
        }

        $recipeStmt->close();
    }

    /*
     * COMPLETE ORDERS
     */

    foreach ($orderIds as $orderId) {

        $stmt = $conn->prepare("
            UPDATE orders

            SET

                status = 'Completed'

            WHERE orderId = ?

            AND restaurantId = ?
        ");

        if (!$stmt) {
            throw new Exception(
                "Prepare failed: " . $conn->error
            );
        }

        $stmt->bind_param(

            "ii",

            $orderId,

            $restaurantId
        );

        if (!$stmt->execute()) {
            throw new Exception(
                "Failed to mark order as completed: " . $stmt->error
            );
        }

        $stmt->close();
    }

    /*
     * FREE TABLES
     *
     * Free every table that had an order on this bill (fix H6 / RMS-010),
     * not just the first order's table.
     */

    if (!empty($billedTableIds)) {

        $stmt = $conn->prepare("
            UPDATE tables

            SET status = 'Free'

            WHERE tableId = ?

            AND restaurantId = ?
        ");

        if (!$stmt) {
            throw new Exception(
                "Prepare failed: " . $conn->error
            );
        }

        foreach ($billedTableIds as $freeTableId) {

            $stmt->bind_param(

                "ii",

                $freeTableId,

                $restaurantId
            );

            if (!$stmt->execute()) {
                throw new Exception(
                    "Failed to free table: " . $stmt->error
                );
            }
        }

        $stmt->close();
    }

    $conn->commit();

    echo json_encode([

        "status" => true,

        "DocId" => $docId,

        "billNo" => $billNumber,

        "seriesName" => $seriesName
    ]);

} catch (Exception $e) {

    $conn->rollback();

    apiError($e->getMessage());
}

$conn->close();
