<?php

abstract class BaseReport
{
    protected $conn;

    //protected $reportId;
	
	protected $docId;

    protected $data = [];
	
	protected $styles = [];

    public function __construct($conn, $docId)
    {
        $this->conn = $conn;
        //$this->reportId = (int)$reportId;
		$this->docId = (int)$docId;
		$this->loadData();
		$this->loadStyles();
    }

    /*
    |--------------------------------------------------------------------------
    | Every report loads its own data
    |--------------------------------------------------------------------------
    */

    abstract protected function loadData();

    /*
    |--------------------------------------------------------------------------
    | Every report renders itself
    |--------------------------------------------------------------------------
    */

    abstract public function render();

    /*
    |--------------------------------------------------------------------------
    | Common Helpers
    |--------------------------------------------------------------------------
    */

    protected function money($amount)
    {
        return number_format((float)$amount, 2);
    }

    // Explicit +/- sign (e.g. "+0.40" / "-0.40"), for the Round Off row.
    protected function signedMoney($amount)
    {
        $amount = (float)$amount;

        return ($amount >= 0 ? "+" : "-") . number_format(abs($amount), 2);
    }

    // Trims trailing zeros for a tax rate label (e.g. "5" not "5.00").
    protected function formatPercent($value)
    {
        return rtrim(rtrim(number_format((float)$value, 2), "0"), ".");
    }

    // Matches bill_calculations.php's $vatSurchargeRate - the printed bill
    // shows VAT and its surcharge as a single combined line (e.g. VAT 13%
    // + a 10% surcharge on that VAT displays as "VAT @14.30%"), so this is
    // the single place that rate is defined for display purposes.
    protected function vatSurchargeRate()
    {
        return 10;
    }

    // Combined "VAT + surcharge" display rate, e.g. 13% VAT -> 14.3%.
    protected function vatDisplayPercent($vatPer)
    {
        return round($vatPer + ($vatPer * $this->vatSurchargeRate() / 100), 2);
    }

    protected function formatDate($date)
    {
        if (empty($date)) {
            return "";
        }

        return date("d-m-Y", strtotime($date));
    }

    protected function e($text)
    {
        return htmlspecialchars(
            (string)$text,
            ENT_QUOTES,
            "UTF-8"
        );
    }
	
	protected function numberToWords1($number)
	{
    return $number;
	}
	
	protected function numberToWords($number)
	{
		$formatter = new NumberFormatter("en_IN", NumberFormatter::SPELLOUT);

		return ucwords($formatter->format($number)) . " Only";
	}
	
	
	protected function loadStyles()
	{
		global $conn;

		$restaurantId = intval(
			$this->data["bill"]["restaurantId"] ?? 0
		);

		if ($restaurantId <= 0) {
			return;
		}

		$stmt = $conn->prepare(

			"SELECT
				`key`,
				value
			 FROM reportsettings
			 WHERE restaurantId = ?"

		);

		$stmt->bind_param(

			"i",

			$restaurantId

		);

		$stmt->execute();

		$result = $stmt->get_result();

		while($row = $result->fetch_assoc())
		{

			$this->styles[$row["key"]] = $row["value"];

		}

		$stmt->close();
	}
	
	protected function style($key, $default = "")
	{

		return $this->styles[$key] ?? $default;

	}
}