<?php

/**
 * Shared bill-totals calculation, used by both generate_bill.php (which
 * persists the result into billMain) and preview_bill.php (which returns
 * the same numbers without writing anything, so the cashier can see the
 * tax/round-off breakdown before actually generating the bill). Keeping
 * this in one place means the "preview" and the real generated bill can
 * never drift apart.
 *
 * Flow: Net Total (all items, pre-discount) -> Discount Applied -> Total
 * Amount After Discount (= netAmt) -> GST/VAT computed ON that discounted
 * amount -> Round Off -> billAmt. GST/VAT items get their own share of the
 * discount (only the portion of each tax bucket that's actually eligible
 * for a discount per menu_items.discount), the same way the overall
 * discountableAmt/nonDiscountableAmt split already works - see
 * assAmtGST/assAmtVAT below, which are the post-discount tax base actually
 * stored in AssAmtGST/AssAmtVAT (matching what those columns are meant to
 * hold: "the amount on which GST or VAT is applicable").
 *
 * Returns an associative array: allItems, discountableAmt,
 * nonDiscountableAmt, discountAmt, netAmt, gstPer, gstAmt, cgstRate,
 * cgstAmt, sgstRate, sgstAmt, assAmtGST, vatPer, vatAmt, surAmt,
 * assAmtVAT, roAmt, billAmt.
 *
 * Throws Exception on any query failure, same messages as before.
 */
function calculateBillTotals($conn, array $orderIds, float $discountPercent)
{
    $allItems = [];
    $discountableAmt = 0;
    $nonDiscountableAmt = 0;

    // Tax split: every item's menu_items.TaxPer is either a GST rate (5 or
    // 18) or the VAT rate (13) - restaurants are expected to use one
    // consistent GST rate and one VAT rate at a time. Each bucket is kept
    // split by discount-eligibility so the discount can be applied to only
    // the discountable share, same as the overall total.
    $assAmtGSTDiscountable = 0;
    $assAmtGSTNonDiscountable = 0;
    $assAmtVATDiscountable = 0;
    $assAmtVATNonDiscountable = 0;
    $gstPer = null;
    $vatPer = null;

    foreach ($orderIds as $orderId) {

        $itemStmt = $conn->prepare("
            SELECT
                oi.itemId,
                oi.itemName,
                oi.portionType,
                oi.price,
                (oi.quantity - oi.cancelledQuantity) AS quantity,
                mi.discount,
                mi.TaxPer AS taxPer
            FROM order_items oi
            JOIN menu_items mi ON oi.itemId = mi.itemId
            WHERE
                oi.orderId = ?
                AND (oi.quantity - oi.cancelledQuantity) > 0
        ");

        if (!$itemStmt) {
            throw new Exception(
                "Prepare failed: " . $conn->error
            );
        }

        $itemStmt->bind_param(
            "i",
            $orderId
        );

        if (!$itemStmt->execute()) {
            throw new Exception(
                "Failed to load order items: " . $itemStmt->error
            );
        }

        $itemResult = $itemStmt->get_result();

        while ($item = $itemResult->fetch_assoc()) {

            $item["orderId"] = $orderId;

            $lineTotal = $item["price"] * $item["quantity"];
            $isDiscountable = intval($item["discount"]) === 1;

            if ($isDiscountable) {
                $discountableAmt += $lineTotal;
            } else {
                $nonDiscountableAmt += $lineTotal;
            }

            $taxPer = $item["taxPer"] !== null
                ? floatval($item["taxPer"])
                : null;

            // A TaxPer of exactly 0 ("Tax Free") is treated the same as no
            // tax at all - excluded from both the GST and VAT buckets, so
            // a tax-free item never produces a phantom "GST @0%"/"VAT @0%"
            // line on the bill. It still counts toward discountableAmt/
            // nonDiscountableAmt/netAmt above, just never toward tax.
            if ($taxPer === 13.0) {
                $vatPer = $taxPer;
                if ($isDiscountable) {
                    $assAmtVATDiscountable += $lineTotal;
                } else {
                    $assAmtVATNonDiscountable += $lineTotal;
                }
            } elseif ($taxPer !== null && $taxPer > 0) {
                $gstPer = $taxPer;
                if ($isDiscountable) {
                    $assAmtGSTDiscountable += $lineTotal;
                } else {
                    $assAmtGSTNonDiscountable += $lineTotal;
                }
            }

            $allItems[] = $item;
        }

        $itemStmt->close();
    }

    $discountAmt = round(
        $discountableAmt * $discountPercent / 100,
        2
    );

    // Pre-tax, post-discount base amount - stored as-is in NetAmt
    // ("Total Amount After Discount" on the bill).
    $netAmt = round(
        ($discountableAmt - $discountAmt) + $nonDiscountableAmt,
        2
    );

    // GST/VAT are computed on the discounted assessable amount, not the
    // raw pre-discount one: only the discountable share of each tax
    // bucket gets the discount applied to it (mirrors discountAmt/netAmt
    // above), the non-discountable share is untouched.
    $assAmtGST = round(
        ($assAmtGSTDiscountable -
            round($assAmtGSTDiscountable * $discountPercent / 100, 2)) +
        $assAmtGSTNonDiscountable,
        2
    );

    $assAmtVAT = round(
        ($assAmtVATDiscountable -
            round($assAmtVATDiscountable * $discountPercent / 100, 2)) +
        $assAmtVATNonDiscountable,
        2
    );

    /*
     * GST / VAT / CGST / SGST / SURCHARGE
     *
     * CGST/SGST are each half of GST, but a raw half (e.g. 26.25 / 2 =
     * 13.125) doesn't round cleanly - so the half is rounded first (to
     * 13.13), then GSTAmt is re-derived as 2x that rounded half (26.26)
     * so GSTAmt == CGSTAmt + SGSTAmt exactly, with no residual mismatch.
     */

    $gstAmt = null;
    $cgstRate = null;
    $cgstAmt = null;
    $sgstRate = null;
    $sgstAmt = null;

    if ($gstPer !== null) {
        $gstAmtRaw = round($assAmtGST * $gstPer / 100, 2);
        $half = round($gstAmtRaw / 2, 2);

        $cgstRate = round($gstPer / 2, 2);
        $sgstRate = $cgstRate;
        $cgstAmt = $half;
        $sgstAmt = $half;
        $gstAmt = round($half * 2, 2);
    }

    $vatAmt = null;
    $surAmt = null;

    // Fixed 10% surcharge on the VAT amount, per the business rule (not
    // charged on GST bills).
    $vatSurchargeRate = 10;

    if ($vatPer !== null) {
        $vatAmt = round($assAmtVAT * $vatPer / 100, 2);
        $surAmt = round($vatAmt * $vatSurchargeRate / 100, 2);
    }

    /*
     * ROUND OFF
     *
     * Rounds the tax-inclusive grand total (base amount + GST/VAT + VAT
     * surcharge) to the nearest rupee. ROAmt is the signed adjustment
     * needed to get there - e.g. grand total 1325.60 rounds up to 1326,
     * so ROAmt is +0.40; 1325.40 rounds down to 1325, so ROAmt is -0.40.
     */

    $grandTotal = $netAmt + ($gstAmt ?? 0) + ($vatAmt ?? 0) + ($surAmt ?? 0);
    $roundedGrandTotal = round($grandTotal);
    $roAmt = round($roundedGrandTotal - $grandTotal, 2);

    // billAmt is always the tax-inclusive grand total rounded to a whole
    // rupee - never in decimals.
    $billAmt = $roundedGrandTotal;

    return [
        "allItems" => $allItems,
        "discountableAmt" => $discountableAmt,
        "nonDiscountableAmt" => $nonDiscountableAmt,
        "discountAmt" => $discountAmt,
        "netAmt" => $netAmt,
        "gstPer" => $gstPer,
        "gstAmt" => $gstAmt,
        "cgstRate" => $cgstRate,
        "cgstAmt" => $cgstAmt,
        "sgstRate" => $sgstRate,
        "sgstAmt" => $sgstAmt,
        "assAmtGST" => $assAmtGST,
        "vatPer" => $vatPer,
        "vatAmt" => $vatAmt,
        "surAmt" => $surAmt,
        "assAmtVAT" => $assAmtVAT,
        "roAmt" => $roAmt,
        "billAmt" => $billAmt,
    ];
}
