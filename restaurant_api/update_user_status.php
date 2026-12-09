<?php

header("Content-Type: application/json");

include "db.php";
require_once "auth.php";
$authUser = requireAuth(["Admin"]);

$data = json_decode(file_get_contents("php://input"), true);

$restaurantId = $authUser["restaurantId"];

$userId = intval($data["userId"] ?? 0);

$isActive = intval($data["isActive"] ?? 0);

// Deactivating the Admin account would lock the restaurant out of staff
// management entirely (Admin is the only role that can log in and manage
// users), so that's blocked outright.
if ($isActive === 0) {

    $roleStmt = $conn->prepare(
        "SELECT role
         FROM users
         WHERE restaurantId = ?
           AND userId = ?"
    );

    $roleStmt->bind_param("ii", $restaurantId, $userId);
    $roleStmt->execute();
    $targetUser = $roleStmt->get_result()->fetch_assoc();
    $roleStmt->close();

    if ($targetUser && $targetUser["role"] === "Admin") {

        echo json_encode([

            "status" => false,

            "message" => "The Admin account cannot be deactivated."

        ]);

        exit;
    }
}

$stmt = $conn->prepare(

    "UPDATE users
     SET isActive = ?
     WHERE restaurantId = ?
	 AND userId = ?"

);

$stmt->bind_param(

    "iii",

    $isActive,

	$restaurantId,

    $userId

);

if($stmt->execute())
{

    // Deactivating a user must also end their live sessions immediately
    // (fix H1 / RMS-005), otherwise an already-issued token keeps working
    // until it expires.
    if ($isActive === 0) {
        $tokenStmt = $conn->prepare(
            "DELETE FROM auth_tokens WHERE userId = ? AND restaurantId = ?"
        );
        $tokenStmt->bind_param("ii", $userId, $restaurantId);
        $tokenStmt->execute();
        $tokenStmt->close();
    }

    echo json_encode([

        "status"=>true

    ]);

}
else
{

    apiError($stmt->error);

}

$stmt->close();

$conn->close();

?>