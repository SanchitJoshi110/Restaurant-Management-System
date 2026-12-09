<?php

/**
 * Per-order secret tokens for the unauthenticated customer self-order flow
 * (fix C4 / RMS-004).
 *
 * The customer app has no login, so before this an outsider could read or
 * modify ANY order just by guessing its (small, sequential) order id. Now
 * place_customer_order.php issues a random token tied to the new order; the
 * customer device stores it and must present it on every later read/update
 * of that order. Staff endpoints are unaffected - they already use real auth
 * tokens (auth.php).
 *
 * Storage reuses the existing mp_registry key/value table (the same table
 * staff shifts live in) so no schema change is needed:
 *   regId='CustOrderToken', description=<orderId>, detail=<sha256(token)>.
 * Only the hash is stored, so a registry read never exposes a live token.
 */

/** Creates and stores a token for a freshly created order, returning the
 *  plaintext token to hand back to the client exactly once. */
function issueCustomerOrderToken($conn, $restaurantId, $orderId)
{
    $token = bin2hex(random_bytes(32));
    $hash = hash("sha256", $token);
    $orderIdStr = (string)(int)$orderId;

    $stmt = $conn->prepare(
        "INSERT INTO mp_registry (restaurantId, regId, description, detail)
         VALUES (?, 'CustOrderToken', ?, ?)"
    );
    $stmt->bind_param("iss", $restaurantId, $orderIdStr, $hash);
    $stmt->execute();
    $stmt->close();

    return $token;
}

/** True if $token is the token issued for this order in this restaurant. */
function verifyCustomerOrderToken($conn, $restaurantId, $orderId, $token)
{
    if (!is_string($token) || $token === "") {
        return false;
    }

    $orderIdStr = (string)(int)$orderId;

    $stmt = $conn->prepare(
        "SELECT detail FROM mp_registry
         WHERE restaurantId = ? AND regId = 'CustOrderToken' AND description = ?"
    );
    $stmt->bind_param("is", $restaurantId, $orderIdStr);
    $stmt->execute();
    $row = $stmt->get_result()->fetch_assoc();
    $stmt->close();

    if (!$row) {
        return false;
    }

    return hash_equals($row["detail"], hash("sha256", $token));
}

/**
 * Guard for the unauthenticated customer endpoints. Ends the request with a
 * 403 JSON error unless the request carries the correct token for this order.
 * Call only on the no-staff-token (customer) path.
 */
function requireCustomerOrderToken($conn, $restaurantId, $orderId, $token)
{
    if (!verifyCustomerOrderToken($conn, $restaurantId, $orderId, $token)) {
        http_response_code(403);
        header("Content-Type: application/json");
        echo json_encode([
            "status" => false,
            "message" => "Not authorized for this order."
        ]);
        exit;
    }
}
