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

    $stmt = $conn->prepare("

        SELECT

            bd.itemName,

            bd.portionType,

            bd.price,

            SUM(
                bd.quantity
            ) AS totalQty,

            SUM(
                bd.quantity *
                bd.price
            ) AS totalAmount

        FROM billDetail bd

        INNER JOIN billMain bm

            ON bd.DocId = bm.DocId

        WHERE

            bm.restaurantId = ?

            AND bd.DocType = 'Sale'

            AND DATE(
                bm.billDate
            ) BETWEEN ? AND ?

        GROUP BY

            bd.itemName,
            bd.portionType,
            bd.price

        ORDER BY

            totalQty DESC,
            bd.itemName ASC,
            bd.portionType ASC

        LIMIT ? OFFSET ?
    ");

    $stmt->bind_param(

        "issii",

        $restaurantId,

        $fromDate,

        $toDate,

        $pageSize,

        $offset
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

    $countStmt = $conn->prepare("

        SELECT COUNT(*) AS total

        FROM (

            SELECT 1

            FROM billDetail bd

            INNER JOIN billMain bm

                ON bd.DocId = bm.DocId

            WHERE

                bm.restaurantId = ?

                AND bd.DocType = 'Sale'

                AND DATE(
                    bm.billDate
                ) BETWEEN ? AND ?

            GROUP BY

                bd.itemName,
                bd.portionType,
                bd.price

        ) AS grouped_items
    ");

    $countStmt->bind_param(
        "iss",
        $restaurantId,
        $fromDate,
        $toDate
    );

    $countStmt->execute();

    $totalItems =
        (int)$countStmt->get_result()
            ->fetch_assoc()["total"];

    $countStmt->close();

    echo json_encode([

        "status" => true,

        "items" => $items,

        "page" => $page,

        "pageSize" => $pageSize,

        "totalItems" => $totalItems
    ]);

} catch (Exception $e) {

    apiError($e->getMessage());
}

$conn->close();