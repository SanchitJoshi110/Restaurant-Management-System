<?php

header("Content-Type: application/json");

include "db.php";
require_once "auth.php";
$authUser = requireAuth(["Admin"]);

$data = json_decode(file_get_contents("php://input"), true);

$restaurantId = $authUser["restaurantId"];

$userId = intval($data["userId"] ?? 0);

// Admin accounts are only ever created via restaurant onboarding - removing
// one here would leave the restaurant with nobody who can log in to manage
// staff at all, so it's blocked outright.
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

        "message" => "The Admin account cannot be removed."

    ]);

    exit;
}

$stmt = $conn->prepare(

	"UPDATE users

	SET

	isActive = 0,

	isRemoved = 1

	WHERE restaurantId = ?

	AND userId = ?"

);

$stmt->bind_param(

    "ii",

	$restaurantId,
	
    $userId

);

if($stmt->execute())
{

    // Removing a user must also end their live sessions immediately
    // (fix H1 / RMS-005).
    $tokenStmt = $conn->prepare(
        "DELETE FROM auth_tokens WHERE userId = ? AND restaurantId = ?"
    );
    $tokenStmt->bind_param("ii", $userId, $restaurantId);
    $tokenStmt->execute();
    $tokenStmt->close();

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