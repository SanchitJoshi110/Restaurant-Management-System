<?php

require_once __DIR__ . "/BaseReport.php";

abstract class BaseBill extends BaseReport
{

    public function __construct($conn, $docId)
    {
        parent::__construct($conn, $docId);

        $this->loadData();
    }

    /*
    |--------------------------------------------------------------------------
    | Load Report Data
    |--------------------------------------------------------------------------
    */

    protected function loadData()
    {

        /*
        |--------------------------------------------------------------------------
        | BILL MAIN
        |--------------------------------------------------------------------------
        */

        $stmt = $this->conn->prepare("
            SELECT billMain.*, t.tableNumber AS tableNumber
            FROM billMain
            LEFT JOIN tables t ON billMain.tableId = t.tableId
            WHERE billMain.DocId = ?
        ");

        $stmt->bind_param(
            "i",
            //$this->reportId
			$this->docId
        );

        $stmt->execute();

        $bill = $stmt
            ->get_result()
            ->fetch_assoc();

        if (!$bill) {

            die("Bill not found.");

        }

        /*
        |--------------------------------------------------------------------------
        | RESTAURANT
        |--------------------------------------------------------------------------
        */

        $stmt = $this->conn->prepare("
            SELECT *
            FROM restaurants
            WHERE restaurantId = ?
        ");

        $stmt->bind_param(
            "i",
            $bill["restaurantId"]
        );

        $stmt->execute();

        $restaurant = $stmt
            ->get_result()
            ->fetch_assoc();

        if (!$restaurant) {

            die("Restaurant not found.");

        }

        /*
        |--------------------------------------------------------------------------
        | BILL ITEMS
        |--------------------------------------------------------------------------
        */

        $stmt = $this->conn->prepare("
            SELECT *
            FROM billDetail
            WHERE DocId = ?
              AND DocType = 'Sale'
            ORDER BY billDetailId
        ");

        $stmt->bind_param(
            "i",
            //$this->reportId
			$this->docId
		);

        $stmt->execute();

        $result = $stmt->get_result();

        $items = [];

        while ($row = $result->fetch_assoc()) {

            $row["lineTotal"] =

                (
                    (float)$row["price"]
                )

                *

                (
                    (int)$row["quantity"]
                );

            $items[] = $row;

        }

        /*
        |--------------------------------------------------------------------------
        | REPORT DATA
        |--------------------------------------------------------------------------
        */

        $this->data = [

            "restaurant" => $restaurant,

            "bill" => $bill,

            "items" => $items

        ];

    }

    /*
    |--------------------------------------------------------------------------
    | Report Sections
    |--------------------------------------------------------------------------
    */
	
	    /*
    |--------------------------------------------------------------------------
    | Header
    |--------------------------------------------------------------------------
    */

protected function renderHeader()
{
?>

<table class="header-table">

    <tr>

        <td class="restaurant-column">

            <div class="report-title">
				 
                TAX INVOICE 

            </div>

            <div class="restaurant-name">

                <?php
                echo $this->e(
                    $this->data["restaurant"]["restaurantName"]
                );
                ?>

            </div>

            <?php
            $address1 = $this->data["restaurant"]["address1"] ?? "";
            $address2 = $this->data["restaurant"]["address2"] ?? "";
            $phone = $this->data["restaurant"]["mobile1"] ?? "";
            $gstin = $this->data["restaurant"]["GstNo"] ?? "";
            ?>

            <?php if (!empty($address1) || !empty($address2)) { ?>

            <div class="restaurant-address">

                <?php echo $this->e($address1); ?>

                <?php if (!empty($address1) && !empty($address2)) { ?><br><?php } ?>

                <?php echo $this->e($address2); ?>

            </div>

            <?php } ?>

            <?php if (!empty($phone) || !empty($gstin)) { ?>

            <table class="restaurant-info">

                <?php if (!empty($phone)) { ?>

                <tr>

                    <td>Phone</td>

                    <td>:</td>

                   <td><?php echo $this->e($phone); ?></td>

                </tr>

                <?php } ?>

                <?php if (!empty($gstin)) { ?>

                <tr>

                    <td>GSTIN</td>

                    <td>:</td>

                    <td><?php echo $this->e($gstin); ?></td>

                </tr>

                <?php } ?>

            </table>

            <?php } ?>

        </td>

        <td class="invoice-column">

            <table class="invoice-info">

                <tr>

                    <td>Invoice No</td>

                    <td>

                        <?php

                        echo $this->e(

                            $this->data["bill"]["seriesName"]

                        );

                        ?>

                        /

                        <?php

                        echo $this->e(

                            $this->data["bill"]["billNo"]

                        );

                        ?>

                    </td>

                </tr>

                <tr>

                    <td>Date</td>

                    <td>

                        <?php

                        echo $this->formatDate(

                            $this->data["bill"]["billDate"]

                        );

                        ?>

                    </td>

                </tr>

                <tr>

                    <td>Payment</td>

                    <td>

                        <?php

                        echo $this->e(

                            $this->data["bill"]["paymentMethod"]

                        );

                        ?>

                    </td>

                </tr>

            </table>

        </td>

    </tr>

</table>

<?php

}
	    /*
    |--------------------------------------------------------------------------
    | Customer
    |--------------------------------------------------------------------------
    */

protected function renderCustomer()
{
?>

<table class="customer-layout">

<tr>

<td class="customer-column">

<div class="section-title">

Customer Details

</div>

<table class="detail-table">

<tr>

<td>Name</td>

<td>

<?php

echo $this->e(

$this->data["bill"]["customerName"]

);

?>

</td>

</tr>

<tr>

<td>Phone</td>

<td>

<?php

echo $this->e(

$this->data["bill"]["customerPhone"]

);

?>

</td>

</tr>

<tr>

<td>Table</td>

<td>

<?php

echo !empty(

$this->data["bill"]["tableId"]

)

?

$this->e(

$this->data["bill"]["tableId"]

)

:

"-";

?>

</td>

</tr>

</table>

</td>

<td class="invoice-detail-column">

<div class="section-title">

Invoice Details

</div>

<table class="detail-table">

<tr>

<td>Bill No</td>

<td>

<?php

echo $this->e(

$this->data["bill"]["seriesName"]

);

?>

/

<?php

echo $this->e(

$this->data["bill"]["billNo"]

);

?>

</td>

</tr>

<tr>

<td>Bill Date</td>

<td>

<?php

echo $this->formatDate(

$this->data["bill"]["billDate"]

);

?>

</td>

</tr>

<tr>

<td>Payment</td>

<td>

<?php

echo $this->e(

$this->data["bill"]["paymentMethod"]

);

?>

</td>

</tr>

</table>

</td>

</tr>

</table>

<?php

}
	
	    /*
    |--------------------------------------------------------------------------
    | Items
    |--------------------------------------------------------------------------
    */

protected function renderItems()
{
?>

<table class="items-table">

    <thead>

        <tr>

            <th style="width:8%;">S.No</th>

            <th>Particulars</th>

            <th style="width:12%;">Portion</th>

            <th style="width:10%;">Qty</th>

            <th style="width:15%;">Rate</th>

            <th style="width:18%;">Amount</th>

        </tr>

    </thead>

    <tbody>

<?php

$serialNo = 1;

$totalRows = 5;

$currentRows = count($this->data["items"]);

foreach ($this->data["items"] as $item)
{

?>

<tr>

    <td class="text-center">

        <?php echo $serialNo++; ?>

    </td>

    <td>

        <?php

        echo $this->e(
            $item["itemName"]
        );

        ?>

    </td>

    <td class="text-center">

        <?php

        echo $this->e(
            $item["portionType"]
        );

        ?>

    </td>

    <td class="text-center">

        <?php

        echo (int)$item["quantity"];

        ?>

    </td>

    <td class="text-right">

        <?php

        echo $this->money(
            $item["price"]
        );

        ?>

    </td>

    <td class="text-right">

        <?php

        echo $this->money(
            $item["lineTotal"]
        );

        ?>

    </td>

</tr>

<?php

}

/*
|--------------------------------------------------------------------------
| Empty Printable Rows
|--------------------------------------------------------------------------
*/

for(
    $i = $currentRows;
    $i < $totalRows;
    $i++
)
{

?>

<tr class="empty-row">

    <td>&nbsp;</td>

    <td></td>

    <td></td>

    <td></td>

    <td></td>

    <td></td>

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

protected function renderAmountWords()
{
?>

<div class="amount-box">

    <div class="box-heading">

        Amount In Words

    </div>

    <div class="amount-content">

        <?php

        /*
        |--------------------------------------------------------------------------
        | Placeholder
        |--------------------------------------------------------------------------
        |
        | Later:
        | Three Hundred Fifty Rupees Only
        |
        */

		/*
        echo $this->money(

            $this->data["bill"]["billAmt"]

        );
		*/
		
		echo $this->numberToWords(

			$this->data["bill"]["billAmt"]

		);

        ?>
		
    </div>

</div>

<?php

}

protected function renderTotals()
{
    $bill = $this->data["bill"];
    $netAmt = $bill["NetAmt"] ?? 0;
    $discountAmt = $bill["discountAmt"] ?? 0;
    $gstPer = $bill["GSTPer"] ?? null;
    $vatPer = $bill["VATPer"] ?? null;
?>

<table class="totals-table">

<tr>

<td>

Net Total

</td>

<td class="text-right">

<?php echo $this->money($netAmt + $discountAmt); ?>

</td>

</tr>

<tr>

<td>

Discount

</td>

<td class="text-right">

<?php echo $this->money($discountAmt); ?>

</td>

</tr>

<tr>
<td>Total Amount After Discount</td>
<td class="text-right"><?php echo $this->money($netAmt); ?></td>
</tr>

<?php if ($gstPer !== null) { ?>

<tr>
<td>GST @<?php echo $this->formatPercent($gstPer); ?>%</td>
<td class="text-right"><?php echo $this->money($bill["GSTAmt"] ?? 0); ?></td>
</tr>

<tr>
<td>CGST @<?php echo $this->formatPercent($bill["CGSTRate"] ?? 0); ?>%</td>
<td class="text-right"><?php echo $this->money($bill["CGSTAmt"] ?? 0); ?></td>
</tr>

<tr>
<td>SGST @<?php echo $this->formatPercent($bill["SGSTRate"] ?? 0); ?>%</td>
<td class="text-right"><?php echo $this->money($bill["SGSTAmt"] ?? 0); ?></td>
</tr>

<?php } ?>

<?php if ($vatPer !== null) { ?>

<tr>
<td>VAT @<?php echo $this->formatPercent($this->vatDisplayPercent($vatPer)); ?>%</td>
<td class="text-right"><?php echo $this->money(($bill["VATAmt"] ?? 0) + ($bill["SurAmt"] ?? 0)); ?></td>
</tr>

<?php } ?>

<tr>
<td>Round Off</td>
<td class="text-right"><?php echo $this->signedMoney($bill["ROAmt"] ?? 0); ?></td>
</tr>

<tr class="grand-total">

<td>

Grand Total

</td>

<td class="text-right">

<?php

echo $this->money(

$this->data["bill"]["billAmt"]

);

?>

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

<table class="footer-table">

<tr>

<td class="footer-left">

<strong>

Terms & Conditions

</strong>

<br><br>

Goods once sold will not be taken back.

<br>

Thank you for visiting.

<br>

Visit Again.

</td>

<td class="footer-right">

<div class="signature">

Authorized Signatory

</div>

</td>

</tr>

</table>

<?php

}
	

public function render()
{
    ob_start();

    $this->renderHtml();

    $html = ob_get_clean();

    require_once dirname(__DIR__) . "/vendor/autoload.php";

    $options = new \Dompdf\Options();
    $options->set("isRemoteEnabled", true);

    $dompdf = new \Dompdf\Dompdf($options);

    $dompdf->loadHtml($html);

    $paper = $this->getPaperSize();

    if (is_array($paper)) {
        $dompdf->setPaper($paper);
    } else {
        $dompdf->setPaper($paper, "portrait");
    }

    $dompdf->render();

    $dompdf->stream(
        "Bill.pdf",
        [
            "Attachment" => false
        ]
    );
}

protected function getPaperSize()
{
    return "A4";
}

// Default A4 invoice layout (fix H7 / RMS-011).
//
// render() (above) feeds this method's output to dompdf. Templates that only
// customise a section (e.g. Restaurant_1Bill / Restaurant_3Bill overriding
// renderFooter) previously had NO renderHtml at all - it was abstract here -
// so they were uninstantiable and the A4 endpoint fatally errored. This
// concrete default assembles the standard invoice from the reusable section
// methods, so those templates now render. (Restaurant_2Bill overrides
// render() entirely and never reaches this; BaseThermalBill overrides
// renderHtml with its own 80mm layout.) CSS is inlined because dompdf does
// not resolve relative stylesheet links the way a browser does.
protected function renderHtml()
{
?>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Invoice</title>
<?php foreach ($this->getCssFiles() as $cssFile) { ?>
<style><?php echo $this->loadCssFile($cssFile); ?></style>
<?php } ?>
</head>
<body>
<div class="invoice">
<table class="invoice-layout">
<tr>
<td colspan="2"><?php $this->renderHeader(); ?></td>
</tr>
<tr>
<td colspan="2"><?php $this->renderCustomer(); ?></td>
</tr>
<tr>
<td colspan="2" class="items-container"><?php $this->renderItems(); ?></td>
</tr>
<tr>
<td class="amount-column"><?php $this->renderAmountWords(); ?></td>
<td class="total-column"><?php $this->renderTotals(); ?></td>
</tr>
<tr>
<td colspan="2"><?php $this->renderFooter(); ?></td>
</tr>
</table>
</div>
</body>
</html>
<?php
}

/** Reads a stylesheet file so its contents can be inlined for dompdf. */
protected function loadCssFile($relativePath)
{
    $path = __DIR__ . "/" . $relativePath;
    return is_file($path) ? file_get_contents($path) : "";
}

protected function getCssFiles()
{
    return [
        "css/report.css"
    ];
}

}