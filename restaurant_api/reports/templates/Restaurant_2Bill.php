<?php

require_once __DIR__ . "/../BaseBill.php";

class Restaurant_2Bill extends BaseBill
{

    public function render()
    {
        ?>
        <!DOCTYPE html>

        <html>

        <head>

            <meta charset="UTF-8">

            <title>Invoice</title>

            <?php

			foreach ($this->getCssFiles() as $cssFile)
			{
			?>

			<link rel="stylesheet" href="<?php echo $cssFile; ?>">

			<?php
			}
			?>
						
			<script>
				window.onload = function () {
					window.print();
				};
			</script>

        </head>

        <body>

        <div class="invoice">

            <table class="invoice-layout">

                <!-- Customer section moved first -->

                <tr>

                    <td colspan="2">

                        <?php $this->renderCustomer(); ?>

                    </td>

                </tr>

                <!-- Header moved below customer -->

                <tr>

                    <td colspan="2">

                        <?php $this->renderHeader(); ?>

                    </td>

                </tr>  

                <tr>

                    <td colspan="2" class="items-container">

                        <?php $this->renderItems(); ?>

                    </td>

                </tr>

                <tr>

                    <td class="amount-column">

                        <?php $this->renderAmountWords(); ?>

                    </td>

                    <td class="total-column">

                        <?php $this->renderTotals(); ?>

                    </td>

                </tr>

                <tr>

                    <td colspan="2">

                        <?php $this->renderFooter(); ?>

                    </td>

                </tr>

            </table>

        </div>

        </body>

        </html>

        <?php
    }
	
	protected function getCssFiles()
{
    return [

        "css/report.css",

        "css/restaurant2.css"

    ];
}

}