<?php

header("Content-Type: application/json");
require_once "db.php";
require_once "auth.php";
$authUser = requireAuth(["Admin"]);

$restaurantId = $authUser["restaurantId"];

$data = json_decode(file_get_contents("php://input"), true);

$userId = intval($data["userId"] ?? 0);

if ($userId <= 0) {
    echo json_encode([
        "status" => false,
        "message" => "User is required"
    ]);
    exit;
}

$userStmt = $conn->prepare(
    "SELECT username FROM users WHERE userId = ? AND restaurantId = ?"
);
$userStmt->bind_param("ii", $userId, $restaurantId);
$userStmt->execute();
$user = $userStmt->get_result()->fetch_assoc();
$userStmt->close();

if (!$user) {
    echo json_encode([
        "status" => false,
        "message" => "User not found"
    ]);
    exit;
}

$stmt = $conn->prepare(
    "SELECT detail FROM mp_registry
     WHERE restaurantId = ? AND regId = 'ShiftID' AND description = ?
     ORDER BY id ASC"
);
$stmt->bind_param("is", $restaurantId, $user["username"]);
$stmt->execute();
$result = $stmt->get_result();

$shifts = [];

while ($row = $result->fetch_assoc()) {
    $shifts[] = $row["detail"];
}

$stmt->close();

echo json_encode([
    "status" => true,
    "data" => $shifts
]);

$conn->close();
