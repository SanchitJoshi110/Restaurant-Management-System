<?php

header("Content-Type: application/json");

require_once "db.php";

// Unauthenticated on purpose - used by the Create Restaurant screen before
// any user/session exists yet, same as create_restaurant.php.

try {

    $stmt = $conn->prepare(
        "SELECT
            GSTSTATEID,
            GSTSTATE,
            GSTSTATECODE
         FROM GstState
         WHERE GSTSTATE != ''
         ORDER BY GSTSTATE ASC"
    );

    if (!$stmt) {
        throw new Exception(
            "Prepare failed: " . $conn->error
        );
    }

    $stmt->execute();

    $result = $stmt->get_result();

    $states = [];

    while ($row = $result->fetch_assoc()) {
        $states[] = $row;
    }

    echo json_encode([

        "status" => true,

        "data" => $states

    ]);

} catch (Exception $e) {

    apiError($e->getMessage());
}

$conn->close();
