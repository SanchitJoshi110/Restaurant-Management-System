<?php

header("Content-Type: application/json");
require_once "db.php";
require_once "auth.php";
$authUser = requireAuth(["Admin"]);

$restaurantId = $authUser["restaurantId"];

$data = json_decode(file_get_contents("php://input"), true);

$userId = intval($data["userId"] ?? 0);
$shifts = $data["shifts"] ?? [];

if ($userId <= 0) {
    echo json_encode([
        "status" => false,
        "message" => "User is required"
    ]);
    exit;
}

$conn->begin_transaction();

try {

    // Look up the target user's current username - never trust a
    // possibly-stale value from the client, and this is also what ties
    // the shift rows to this specific staff member (mp_registry has no
    // userId column, per the general-purpose key/value design).
    $userStmt = $conn->prepare(
        "SELECT username FROM users WHERE userId = ? AND restaurantId = ?"
    );
    $userStmt->bind_param("ii", $userId, $restaurantId);
    $userStmt->execute();
    $user = $userStmt->get_result()->fetch_assoc();
    $userStmt->close();

    if (!$user) {
        throw new Exception("User not found");
    }

    $username = $user["username"];

    $deleteStmt = $conn->prepare(
        "DELETE FROM mp_registry
         WHERE restaurantId = ? AND regId = 'ShiftID' AND description = ?"
    );
    $deleteStmt->bind_param("is", $restaurantId, $username);
    $deleteStmt->execute();
    $deleteStmt->close();

    if (!empty($shifts)) {
        $insertStmt = $conn->prepare(
            "INSERT INTO mp_registry (restaurantId, regId, description, detail)
             VALUES (?, 'ShiftID', ?, ?)"
        );

        foreach ($shifts as $shift) {
            $detail = trim($shift);

            if ($detail === "") {
                continue;
            }

            $insertStmt->bind_param("iss", $restaurantId, $username, $detail);
            $insertStmt->execute();
        }

        $insertStmt->close();
    }

    $conn->commit();

    echo json_encode([
        "status" => true,
        "message" => "Shifts saved successfully"
    ]);

} catch (Exception $e) {
    $conn->rollback();
    apiError($e->getMessage());
}

$conn->close();
