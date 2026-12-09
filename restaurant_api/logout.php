<?php

header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");

require_once "auth.php";

// Any logged-in user may log themselves out - no role restriction.
$authUser = requireAuth();

$token = getBearerToken();

$stmt = $conn->prepare("DELETE FROM auth_tokens WHERE token = ?");
$stmt->bind_param("s", $token);
$stmt->execute();
$stmt->close();

echo json_encode([
    "status" => true,
    "message" => "Logged out"
]);

$conn->close();
