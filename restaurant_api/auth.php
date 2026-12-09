<?php

require_once __DIR__ . "/db.php";
require_once __DIR__ . "/trusted_time.php";

/*
|--------------------------------------------------------------------------
| Token Authentication ("login wristband")
|--------------------------------------------------------------------------
|
| Every protected endpoint calls requireAuth() (or optionalAuth() for the
| few endpoints shared with the unauthenticated customer flow) right after
| requiring db.php. The returned userId/restaurantId/role must be used
| instead of any restaurantId/userId the client sent in the request body
| or query string - those are no longer trusted.
|
*/

/**
 * Validates the bearer token on the current request. Ends the request
 * with a 401/403 JSON response if the token is missing, invalid,
 * expired, or (when $allowedRoles is non-empty) not permitted for this
 * endpoint. Returns ["userId", "restaurantId", "role"] on success.
 */
function requireAuth($allowedRoles = [])
{
    global $conn;

    $token = getBearerToken();

    if ($token === null) {
        respondUnauthorized("Missing authentication token");
    }

    // Join users so a token stops working the moment the account is
    // deactivated or removed (fix H1 / RMS-005) - previously a token stayed
    // valid for its full 24h even after an admin disabled the staff member.
    $stmt = $conn->prepare(
        "SELECT t.userId, t.restaurantId, t.role, t.expiresAt,
                u.isActive, u.isRemoved
         FROM auth_tokens t
         JOIN users u ON u.userId = t.userId
         WHERE t.token = ?"
    );
    $stmt->bind_param("s", $token);
    $stmt->execute();
    $row = $stmt->get_result()->fetch_assoc();
    $stmt->close();

    if (!$row) {
        respondUnauthorized("Invalid authentication token");
    }

    if ((int)$row["isActive"] !== 1 || (int)$row["isRemoved"] !== 0) {
        respondUnauthorized("Your account is no longer active. Please log in again.");
    }

    // expiresAt was written by login.php via trustedNow(), i.e. already in
    // Asia/Kolkata - trustedParseStored() (not strtotime(), which reads
    // this server's own ambient timezone) and trustedTimestamp() (not
    // time()) keep both sides of this comparison on the same trusted
    // clock, immune to this host's clock/timezone being wrong.
    if (trustedParseStored($row["expiresAt"]) < trustedTimestamp()) {
        respondUnauthorized("Session expired, please log in again");
    }

    if (!empty($allowedRoles) && !in_array($row["role"], $allowedRoles, true)) {
        respondForbidden("Not authorized for this action");
    }

    return [
        "userId" => (int)$row["userId"],
        "restaurantId" => (int)$row["restaurantId"],
        "role" => $row["role"],
    ];
}

/**
 * Same as requireAuth(), but returns null instead of rejecting the
 * request when no token is present. For endpoints also used by the
 * unauthenticated customer self-order flow: still works without a
 * token, but uses the token's restaurantId/role when one is supplied
 * (i.e. when a staff member is the one calling it).
 */
function optionalAuth($allowedRoles = [])
{
    if (getBearerToken() === null) {
        return null;
    }

    return requireAuth($allowedRoles);
}

function getBearerToken()
{
    $header = $_SERVER["HTTP_AUTHORIZATION"]
        ?? $_SERVER["REDIRECT_HTTP_AUTHORIZATION"]
        ?? "";

    if ($header === "" && function_exists("getallheaders")) {
        foreach (getallheaders() as $name => $value) {
            if (strtolower($name) === "authorization") {
                $header = $value;
                break;
            }
        }
    }

    if (preg_match('/Bearer\s+(.+)/i', $header, $matches)) {
        return trim($matches[1]);
    }

    return null;
}

function respondUnauthorized($message)
{
    http_response_code(401);
    header("Content-Type: application/json");
    echo json_encode([
        "status" => false,
        "message" => $message
    ]);
    exit;
}

function respondForbidden($message)
{
    http_response_code(403);
    header("Content-Type: application/json");
    echo json_encode([
        "status" => false,
        "message" => $message
    ]);
    exit;
}
