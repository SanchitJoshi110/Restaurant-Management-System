<?php

// Loads local, non-committed server settings (DB credentials, BASE_URL).
// See config.example.php for the template and setup instructions.

// Every endpoint loads this file (directly or via db.php), so the CORS
// header is set once here rather than repeated per-file - needed for the
// Flutter web build, since browsers block cross-origin requests without it.
header("Access-Control-Allow-Origin: *");

$localConfigPath = __DIR__ . "/config.local.php";

if (!file_exists($localConfigPath)) {
    die(json_encode([
        "status" => false,
        "message" => "Missing restaurant_api/config.local.php. Copy " .
            "config.example.php to config.local.php and fill in your " .
            "local settings."
    ]));
}

require_once $localConfigPath;

/*
|--------------------------------------------------------------------------
| Error Handling
|--------------------------------------------------------------------------
|
| PHP's own errors/warnings/notices are logged to a file, never displayed
| in the response - a raw PHP error would break JSON output and leak
| server details (file paths, queries, etc.) to the client.
|
*/

error_reporting(E_ALL);
ini_set("display_errors", "0");
ini_set("log_errors", "1");
ini_set("error_log", __DIR__ . "/php_errors.log");

/**
 * Logs a technical error detail server-side and echoes a safe, generic
 * JSON error response. Use this instead of echoing $e->getMessage(),
 * $stmt->error or $conn->error directly - those can contain raw
 * database/PHP details that should never reach the client.
 */
function apiError($detail, $userMessage = "Something went wrong. Please try again.")
{
    error_log($detail);

    echo json_encode([
        "status" => false,
        "message" => $userMessage
    ]);
}
