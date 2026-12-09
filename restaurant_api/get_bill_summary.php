<?php

header("Content-Type: application/json");

require_once "db.php";
require_once "auth.php";
$authUser = requireAuth(["Cashier", "Admin"]);

$data = json_decode(
    file_get_contents("php://input"),
    true
);

$fromDate =
    $data["fromDate"] ?? null;

$toDate =
    $data["toDate"] ?? null;

$restaurantId = $authUser["restaurantId"];

$billSearch =
    trim(
        $data["billSearch"] ?? ""
    );

// A Cashier can only ever see their own bills - never trust a
// cashierUserId the client sends for that role, always force it to the
// authenticated user's own id. Admin is the only role allowed to pick a
// specific cashier (or "All Cashiers" = no filter) via the client value.
if ($authUser["role"] === "Cashier") {
    $cashierUserId = $authUser["userId"];
} else {
    $cashierUserId = intval($data["cashierUserId"] ?? 0);
}

$hasCashierFilter = $cashierUserId > 0;

$page = intval($data["page"] ?? 1);
if ($page < 1) {
    $page = 1;
}

$pageSize = intval($data["pageSize"] ?? 50);
if ($pageSize < 1) {
    $pageSize = 50;
}

$offset = ($page - 1) * $pageSize;

if (
    empty($fromDate) ||
    empty($toDate)
) {

    echo json_encode([

        "status" => false,

        "message" =>
            "Invalid request"
    ]);

    exit;
}

try {

    /*
     * BILL LIST
     */
		if (!empty($billSearch)) {

			$searchValue =
				"%$billSearch%";

			$cashierClause = $hasCashierFilter ? " AND userId = ?" : "";

			$stmt = $conn->prepare("

				SELECT

					DocId,

					billNo,

					seriesName,

					customerName,

					paymentMethod,

					billAmt,

					billDate

				FROM billMain

				WHERE

					restaurantId = ?

					AND CONCAT(

						seriesName,

						'/',

						billNo

					) LIKE ?
					$cashierClause

				ORDER BY billDate DESC, DocId DESC

				LIMIT ? OFFSET ?
			");

			$listTypes = "is";
			$listParams = [$restaurantId, $searchValue];

			if ($hasCashierFilter) {
				$listTypes .= "i";
				$listParams[] = $cashierUserId;
			}

			$listTypes .= "ii";
			$listParams[] = $pageSize;
			$listParams[] = $offset;

			$stmt->bind_param($listTypes, ...$listParams);

			$countStmt = $conn->prepare("

				SELECT COUNT(*) AS total

				FROM billMain

				WHERE

					restaurantId = ?

					AND CONCAT(

						seriesName,

						'/',

						billNo

					) LIKE ?
					$cashierClause
			");

			$countTypes = "is";
			$countParams = [$restaurantId, $searchValue];

			if ($hasCashierFilter) {
				$countTypes .= "i";
				$countParams[] = $cashierUserId;
			}

			$countStmt->bind_param($countTypes, ...$countParams);

		} else {

			$cashierClause = $hasCashierFilter ? " AND userId = ?" : "";

			$stmt = $conn->prepare("

				SELECT

					DocId,

					billNo,

					seriesName,

					customerName,

					paymentMethod,

					billAmt,

					billDate

				FROM billMain

				WHERE

					restaurantId = ?

					AND DATE(billDate)
						BETWEEN ? AND ?
					$cashierClause

				ORDER BY billDate DESC, DocId DESC

				LIMIT ? OFFSET ?
			");

			$listTypes = "iss";
			$listParams = [$restaurantId, $fromDate, $toDate];

			if ($hasCashierFilter) {
				$listTypes .= "i";
				$listParams[] = $cashierUserId;
			}

			$listTypes .= "ii";
			$listParams[] = $pageSize;
			$listParams[] = $offset;

			$stmt->bind_param($listTypes, ...$listParams);

			$countStmt = $conn->prepare("

				SELECT COUNT(*) AS total

				FROM billMain

				WHERE

					restaurantId = ?

					AND DATE(billDate)
						BETWEEN ? AND ?
					$cashierClause
			");

			$countTypes = "iss";
			$countParams = [$restaurantId, $fromDate, $toDate];

			if ($hasCashierFilter) {
				$countTypes .= "i";
				$countParams[] = $cashierUserId;
			}

			$countStmt->bind_param($countTypes, ...$countParams);
		}
    $stmt->execute();

    $result =
        $stmt->get_result();

    $bills = [];

    while (

        $row =
            $result->fetch_assoc()

    ) {

        $bills[] = $row;
    }

    $stmt->close();

    $countStmt->execute();

    $totalBillsList =
        (int)$countStmt->get_result()
            ->fetch_assoc()["total"];

    $countStmt->close();

    $cashierClause = $hasCashierFilter ? " AND userId = ?" : "";

    $rangeTypes = "iss";
    $rangeParams = [$restaurantId, $fromDate, $toDate];

    if ($hasCashierFilter) {
        $rangeTypes .= "i";
        $rangeParams[] = $cashierUserId;
    }

    /*
     * TOTAL BILLS
     */

    $stmt = $conn->prepare("

        SELECT

            COUNT(*) AS totalBills,

            COALESCE(
                SUM(billAmt),
                0
            ) AS grandTotal

        FROM billMain

        WHERE

            restaurantId = ?

            AND DATE(billDate)
                BETWEEN ? AND ?
            $cashierClause
    ");

    $stmt->bind_param($rangeTypes, ...$rangeParams);

    $stmt->execute();

    $summary =
        $stmt->get_result()
            ->fetch_assoc();

    $stmt->close();

    /*
     * CASH COLLECTION
     */

    $cashCollection = 0;

    $stmt = $conn->prepare("

        SELECT

            COALESCE(
                SUM(billAmt),
                0
            ) AS total

        FROM billMain

        WHERE

            restaurantId = ?

            AND paymentMethod = 'Cash'

            AND DATE(billDate)
                BETWEEN ? AND ?
            $cashierClause
    ");

    $stmt->bind_param($rangeTypes, ...$rangeParams);

    $stmt->execute();

    $cashCollection =
        $stmt->get_result()
            ->fetch_assoc()["total"];

    $stmt->close();

    /*
     * CARD COLLECTION
     */

    $cardCollection = 0;

    $stmt = $conn->prepare("

        SELECT

            COALESCE(
                SUM(billAmt),
                0
            ) AS total

        FROM billMain

        WHERE

            restaurantId = ?

            AND paymentMethod = 'Card'

            AND DATE(billDate)
                BETWEEN ? AND ?
            $cashierClause
    ");

    $stmt->bind_param($rangeTypes, ...$rangeParams);

    $stmt->execute();

    $cardCollection =
        $stmt->get_result()
            ->fetch_assoc()["total"];

    $stmt->close();

    /*
     * UPI COLLECTION
     */

    $upiCollection = 0;

    $stmt = $conn->prepare("

        SELECT

            COALESCE(
                SUM(billAmt),
                0
            ) AS total

        FROM billMain

        WHERE

            restaurantId = ?

            AND paymentMethod = 'UPI'

            AND DATE(billDate)
                BETWEEN ? AND ?
            $cashierClause
    ");

    $stmt->bind_param($rangeTypes, ...$rangeParams);

    $stmt->execute();

    $upiCollection =
        $stmt->get_result()
            ->fetch_assoc()["total"];

    $stmt->close();

    echo json_encode([

        "status" => true,

        "summary" => [

            "totalBills" =>
                (int)$summary["totalBills"],

            "cashCollection" =>
                (double)$cashCollection,

            "cardCollection" =>
                (double)$cardCollection,

            "upiCollection" =>
                (double)$upiCollection,

            "grandTotal" =>
                (double)$summary["grandTotal"]
        ],

        "bills" => $bills,

        "page" => $page,

        "pageSize" => $pageSize,

        "totalBillsList" => $totalBillsList
    ]);

} catch (Exception $e) {

    apiError($e->getMessage());
}

$conn->close();