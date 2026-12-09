<?php

header("Content-Type: application/json");

require_once "db.php";
require_once "auth.php";
$authUser = requireAuth(["Cashier", "Admin"]);

$data = json_decode(
    file_get_contents("php://input"),
    true
);

$docId =
    $data["DocId"] ?? null;

$restaurantId = $authUser["restaurantId"];

if (
    empty($docId)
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
     * BILL HEADER
     */

    $stmt = $conn->prepare("

        SELECT

            DocId,

            billNo,

            seriesName,

            customerName,

            customerPhone,

            paymentMethod,

            billAmt,

            discountAmt,

            billDate,

            paidAt

        FROM billMain

        WHERE

            DocId = ?

            AND restaurantId = ?
    ");

    $stmt->bind_param(

        "ii",

        $docId,

        $restaurantId
    );

    $stmt->execute();

    $header =
        $stmt->get_result()
            ->fetch_assoc();

    $stmt->close();

    if (!$header) {

        throw new Exception(
            "Bill not found"
        );
    }

    /*
     * BILL ITEMS
     */

    $stmt = $conn->prepare("

        SELECT

            orderId,

            itemName,

            portionType,

            price,

            quantity

        FROM billDetail

        WHERE DocId = ?
          AND DocType = 'Sale'

        ORDER BY billDetailId ASC
    ");

    $stmt->bind_param(
        "i",
        $docId
    );

    $stmt->execute();

    $result =
        $stmt->get_result();

    $items = [];

    while (
        $row =
            $result->fetch_assoc()
    ) {

        $items[] = $row;
    }

    $stmt->close();

    echo json_encode([

        "status" => true,

        "header" => $header,

        "items" => $items
    ]);

} catch (Exception $e) {

    // "Bill not found" is a deliberate, safe message - show it as-is,
    // unlike a raw database/PHP error which apiError() would normally
    // replace with a generic one.
    apiError($e->getMessage(), $e->getMessage());
}

$conn->close();