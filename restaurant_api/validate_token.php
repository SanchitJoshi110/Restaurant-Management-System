<?php

header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");

require_once "auth.php";

// Any logged-in role may check its own token - requireAuth() already
// responds 401 and exits if the token is missing, invalid or expired,
// so reaching this line means the saved session is still good.
$authUser = requireAuth();

echo json_encode([
    "status" => true,
    "message" => "Token valid"
]);

$conn->close();
