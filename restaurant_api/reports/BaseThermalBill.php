<?php

require_once __DIR__ . "/BaseBill.php";

abstract class BaseThermalBill extends BaseBill
{

    /*
    |--------------------------------------------------------------------------
    | Document
    |--------------------------------------------------------------------------
    |
    | Assembles the full receipt out of the section methods below. Restaurant
    | specific templates should override individual sections (e.g. footer,
    | QR code) rather than this method.
    |
    */

    protected function renderHtml()
    {
?>
<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8">
<title>Thermal Receipt</title>
<?php foreach ($this->getCssFiles() as $css) { ?>
<style><?php echo $this->loadCss($css); ?></style>
<?php } ?>
</head>
<body>
<div class="thermal-container">
<?php

$this->renderGstMobileRow();
$this->renderRestaurant();
$this->renderInvoiceTitle();

$this->renderSeparator();

$this->renderBillInfo();

$this->renderSeparator();

$this->renderItems();

$this->renderSeparator();

$this->renderTotals();

if ($this->hasQRCode()) {

    $this->renderSeparator();

    $this->renderQRCode();

}

$this->renderSeparator();

$this->renderFooter();

?>
</div>
</body>
</html>
<?php
    }

    /*
    |--------------------------------------------------------------------------
    | GST / Mobile Row
    |--------------------------------------------------------------------------
    |
    | Top strip showing the restaurant's GST number and contact mobile.
    | Values are restaurant-configurable via reportsettings; fall back to the
    | original placeholder text when not configured, so existing receipts
    | keep rendering exactly as before.
    |
    */

    protected function renderGstMobileRow()
    {
        $gstNo = $this->data["restaurant"]["GstNo"]
            ?? $this->style("thermal_gstin", "");

        $mobile = $this->data["restaurant"]["mobile1"]
            ?? $this->style("thermal_phone", "");
?>

<table class="receipt-table gst-mobile-table">

<tr>

<td class="left small-text">
<?php if (!empty($gstNo)) { ?>GST No. <?php echo $this->e($gstNo); ?><?php } ?>
</td>

<td class="right small-text">
<?php if (!empty($mobile)) { ?>Mob. <?php echo $this->e($mobile); ?><?php } ?>
</td>

</tr>

</table>

<?php
    }

    /*
    |--------------------------------------------------------------------------
    | Restaurant
    |--------------------------------------------------------------------------
    */

    protected function renderRestaurant()
    {
        $addressLine1 = $this->data["restaurant"]["address1"]
            ?? $this->style("thermal_address_line1", "");

        $addressLine2 = $this->data["restaurant"]["address2"]
            ?? $this->style("thermal_address_line2", "");
?>

<table class="receipt-table restaurant-table">

<tr>

<td class="center restaurant-name">
<?php echo $this->e($this->data["restaurant"]["restaurantName"]); ?>
</td>

</tr>

<?php if (!empty($addressLine1) || !empty($addressLine2)) { ?>

<tr>

<td class="center address-line">
<?php echo $this->e($addressLine1); ?>
<?php if (!empty($addressLine1) && !empty($addressLine2)) { ?><br><?php } ?>
<?php echo $this->e($addressLine2); ?>
</td>

</tr>

<?php } ?>

</table>

<?php
    }

    /*
    |--------------------------------------------------------------------------
    | Invoice Title (SAC code + document type)
    |--------------------------------------------------------------------------
    |
    | SAC code is optional per restaurant and only shown when configured.
    |
    */

    protected function renderInvoiceTitle()
    {
        $sacCode = $this->style("thermal_sac_code", "");
?>

<table class="receipt-table invoice-title-table">

<?php if (!empty($sacCode)) { ?>

<tr>

<td class="center sac-code">
<?php echo $this->e($sacCode); ?>
</td>

</tr>

<?php } ?>

<tr>

<td class="center invoice-title">
TAX INVOICE
</td>

</tr>

</table>

<?php
    }

    /*
    |--------------------------------------------------------------------------
    | Bill Information
    |--------------------------------------------------------------------------
    */

    protected function renderBillInfo()
    {
        $seriesName = $this->data["bill"]["seriesName"] ?? "";
        $billNo     = $this->data["bill"]["billNo"] ?? "";

        $billNumberDisplay = !empty($seriesName)
            ? $seriesName . "/" . $billNo
            : (string)$billNo;

        $tableLabel = !empty($this->data["bill"]["tableNumber"])
            ? $this->data["bill"]["tableNumber"]
            : (!empty($this->data["bill"]["tableId"]) ? $this->data["bill"]["tableId"] : "");
?>

<table class="receipt-table info-table">

<tr>

<td class="left">
Bill No. <?php echo $this->e($billNumberDisplay); ?>
</td>

<td class="right">
<?php echo $this->formatThermalDate($this->data["bill"]["billDate"]); ?>
</td>

</tr>

<?php if (!empty($tableLabel)) { ?>

<tr>

<td class="left" colspan="2">
Table No. <?php echo $this->e($tableLabel); ?>
</td>

</tr>

<?php } ?>

</table>

<?php
    }

    /*
    |--------------------------------------------------------------------------
    | Separator
    |--------------------------------------------------------------------------
    */

    protected function renderSeparator()
    {
?>

<div class="separator"></div>

<?php
    }

    /*
    |--------------------------------------------------------------------------
    | QR Support
    |--------------------------------------------------------------------------
    */

    protected function hasQRCode()
    {
        return false;
    }

    protected function renderQRCode()
    {
        // Restaurant specific
    }

    /*
    |--------------------------------------------------------------------------
    | Items
    |--------------------------------------------------------------------------
    */

    protected function renderItems()
    {
?>

<table class="receipt-table items-table">

    <thead>

        <tr>

            <th class="left item-column">
                Item Description
            </th>

            <th class="center qty-column">
                Qnty
            </th>

            <th class="right rate-column">
                Rate
            </th>

            <th class="right amount-column">
                Amount
            </th>

        </tr>

    </thead>

    <tbody>

<?php

foreach ($this->data["items"] as $item) {

    $qty = $this->formatQuantity($item["quantity"]);

?>

<tr>

    <td class="item-name">

        <?php echo $this->e($item["itemName"]); ?>

        <?php if (!empty($item["portionType"])) { ?>

            <div class="portion">
                <?php echo "(" . $this->e($item["portionType"]) . ")"; ?>
            </div>

        <?php } ?>

    </td>

    <td class="center">
        <?php echo $qty; ?>
    </td>

    <td class="right">
        <?php echo $this->formatRate($item["price"]); ?>
    </td>

    <td class="right amount">
        <?php echo $this->money($item["lineTotal"]); ?>
    </td>

</tr>

<?php

}

?>

    </tbody>

</table>

<?php
    }

    /*
    |--------------------------------------------------------------------------
    | Totals
    |--------------------------------------------------------------------------
    */

    protected function renderTotals()
    {
        $totals = $this->computeThermalTotals();
?>

<table class="receipt-table totals-table">

<?php

$this->renderTotalRow("Net Total", $totals["grossAmt"]);
$this->renderTotalRow("Discount", $totals["discountAmt"]);
$this->renderTotalRow("Total Amount After Discount", $totals["subtotal"]);

if ($totals["gstPer"] !== null) {
    $this->renderTotalRow("GST @" . $this->formatPercent($totals["gstPer"]) . "%", $totals["gstAmt"]);
    $this->renderTotalRow("CGST @" . $this->formatPercent($totals["cgstRate"]) . "%", $totals["cgstAmt"]);
    $this->renderTotalRow("SGST @" . $this->formatPercent($totals["sgstRate"]) . "%", $totals["sgstAmt"]);
}

if ($totals["vatPer"] !== null) {
    $vatDisplayPer = $this->vatDisplayPercent($totals["vatPer"]);
    $this->renderTotalRow(
        "VAT @" . $this->formatPercent($vatDisplayPer) . "%",
        $totals["vatAmt"] + $totals["surAmt"]
    );
}

$this->renderSignedTotalRow("Round Off", $totals["roAmt"]);

?>

<tr class="grand-total">

    <td>
        Grand Total
    </td>

    <td class="right">
        <?php echo $this->money($totals["netTotal"]); ?>
    </td>

</tr>

</table>

<?php

        $this->renderSeparator();

        $this->renderAmountInWords();
    }

    /*
    |--------------------------------------------------------------------------
    | Total Row
    |--------------------------------------------------------------------------
    */

    protected function renderTotalRow($title, $amount)
    {
?>

<tr>

    <td>
        <?php echo $this->e($title); ?>
    </td>

    <td class="right">
        <?php echo $this->money($amount); ?>
    </td>

</tr>

<?php
    }

    protected function renderSignedTotalRow($title, $amount)
    {
?>

<tr>

    <td>
        <?php echo $this->e($title); ?>
    </td>

    <td class="right">
        <?php echo $this->signedMoney($amount); ?>
    </td>

</tr>

<?php
    }

    /*
    |--------------------------------------------------------------------------
    | Amount In Words
    |--------------------------------------------------------------------------
    */

    protected function renderAmountInWords()
    {
        $totals = $this->computeThermalTotals();
?>

<table class="receipt-table amount-table">

<tr>

<td>
Please pay Rs. <?php echo $this->numberToWords($totals["netTotal"]); ?>
</td>

</tr>

</table>

<?php
    }

    /*
    |--------------------------------------------------------------------------
    | Footer
    |--------------------------------------------------------------------------
    */

    protected function renderFooter()
    {
?>

<table class="receipt-table footer-table">

<tr>

<td class="center footer-thanks">
THANKS! VISIT AGAIN
</td>

</tr>

<tr>

<td class="center footer-credit">
Developed By : MultiPro Software
</td>

</tr>

</table>

<?php
    }

    /*
    |--------------------------------------------------------------------------
    | Totals Calculation
    |--------------------------------------------------------------------------
    |
    | subtotal/grossAmt are pre-tax (based on NetAmt); netTotal is the final
    | tax-inclusive rounded whole-rupee amount already stored in billAmt by
    | generate_bill.php, so the receipt always matches Bill Summary exactly.
    |
    */

    protected function computeThermalTotals()
    {
        $bill = $this->data["bill"];

        $subtotal = (float)($bill["NetAmt"] ?? 0);
        $discountAmt = (float)($bill["discountAmt"] ?? 0);
        $grossAmt = $subtotal + $discountAmt;

        return [
            "subtotal"    => $subtotal,
            "discountAmt" => $discountAmt,
            "grossAmt"    => $grossAmt,
            "netTotal"    => (float)($bill["billAmt"] ?? 0),
            "gstPer"      => $bill["GSTPer"] ?? null,
            "gstAmt"      => $bill["GSTAmt"] ?? 0,
            "cgstRate"    => $bill["CGSTRate"] ?? 0,
            "cgstAmt"     => $bill["CGSTAmt"] ?? 0,
            "sgstRate"    => $bill["SGSTRate"] ?? 0,
            "sgstAmt"     => $bill["SGSTAmt"] ?? 0,
            "vatPer"      => $bill["VATPer"] ?? null,
            "vatAmt"      => $bill["VATAmt"] ?? 0,
            "surAmt"      => $bill["SurAmt"] ?? 0,
            "roAmt"       => $bill["ROAmt"] ?? 0,
        ];
    }

    /*
    |--------------------------------------------------------------------------
    | Formatting Helpers
    |--------------------------------------------------------------------------
    */

    protected function formatQuantity($quantity)
    {
        return rtrim(rtrim(number_format((float)$quantity, 2), "0"), ".");
    }

    protected function formatRate($amount)
    {
        return rtrim(rtrim(number_format((float)$amount, 2), "0"), ".");
    }

    protected function formatThermalDate($date)
    {
        if (empty($date)) {
            return "";
        }

        return date("d-m-Y", strtotime($date));
    }

    /*
    |--------------------------------------------------------------------------
    | Paper / Assets
    |--------------------------------------------------------------------------
    */

    protected function getCssFiles()
    {
        return [
            "css/thermal.css"
        ];
    }

    /*
    |--------------------------------------------------------------------------
    | CSS Loader
    |--------------------------------------------------------------------------
    |
    | Reads a stylesheet's contents so it can be inlined into a <style> block.
    | dompdf's loadHtml() has no working-directory context, so a relative
    | <link href="..."> can silently fail to resolve; inlining avoids that
    | entirely regardless of base path/protocol configuration.
    |
    */

    protected function loadCss($relativePath)
    {
        $fullPath = __DIR__ . "/" . $relativePath;

        if (!file_exists($fullPath)) {
            return "";
        }

        return file_get_contents($fullPath);
    }

    protected function getPaperSize()
    {
        return [
            0,
            0,
            226.77,
            $this->calculatePaperHeight()
        ];
    }

    // Calibrated against css/thermal.css's actual font-size/line-height/
    // padding per section (not guessed), so the PDF page height matches
    // the real rendered content instead of leaving a large trailing blank
    // gap. Constants below are per-section pt totals (px measurements from
    // the CSS x 0.75, dompdf's px->pt ratio at 96dpi), each rounded up a
    // little for font-metric safety margin. Keep in sync with
    // css/thermal.css if that file's sizes/paddings change.
    protected function calculatePaperHeight()
    {
        $totals = $this->computeThermalTotals();
        $bill = $this->data["bill"];

        $height =
            12  // @page top+bottom margin
            + 75  // GST/mobile row + restaurant name/address + invoice title + separator
            + 26  // items table header row + separator
            + 72  // totals table margin + Net/Discount/After-Discount rows + grand total row + separator
            + 26  // amount-in-words + separator
            + 30; // footer

        // Bill info block (bill no/date, optional table no) + separator
        $tableLabel = !empty($bill["tableNumber"])
            ? $bill["tableNumber"]
            : (!empty($bill["tableId"]) ? $bill["tableId"] : "");

        $billInfoRows = !empty($tableLabel) ? 2 : 1;
        $height += ($billInfoRows * 12) + 8;

        // Item rows - a taller allowance when the italic portion-type line
        // is present (e.g. "(FULL)"), since that wraps the cell to 2 lines.
        foreach ($this->data["items"] as $item) {
            $height += !empty($item["portionType"]) ? 26 : 17;
        }

        // Tax breakdown rows (GST/CGST/SGST, VAT, Round Off)
        $taxRowCount = 1; // Round Off always rendered

        if ($totals["gstPer"] !== null) {
            $taxRowCount += 3; // GST, CGST, SGST
        }

        if ($totals["vatPer"] !== null) {
            $taxRowCount += 1; // VAT (combined with surcharge)
        }

        $height += $taxRowCount * 14;

        // Small flat safety buffer for font-metric rounding.
        return $height + 20;
    }

}
