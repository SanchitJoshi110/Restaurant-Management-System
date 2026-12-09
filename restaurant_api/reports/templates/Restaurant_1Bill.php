<?php

require_once __DIR__ . "/../BaseBill.php";

class Restaurant_1Bill extends BaseBill
{

    protected function renderFooter()
    {
        ?>

        <table class="footer-table">

            <tr>

                <td class="footer-left">

                    <strong>

                        T&C apply*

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

}

