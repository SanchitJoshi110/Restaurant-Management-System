<?php

header("Content-Type: application/json");

require_once "db.php";

// Unauthenticated on purpose - this provisions a brand new restaurant
// before any user/session for it exists yet, same as login.php.

$data = json_decode(file_get_contents("php://input"), true);

// Operator secret gate (fix M4 / RMS-016). Onboarding runs before any user
// exists, so it can't use the normal auth token - instead it requires a
// shared secret configured server-side in config.local.php (ONBOARDING_SECRET)
// and sent by the app's onboarding password box. Previously the endpoint was
// open to anyone who found the URL; the app's "1234" check was client-side
// only. Fails closed: if the secret isn't configured, onboarding is disabled.
$onboardingSecret = (string)($data["onboardingSecret"] ?? "");

if (
    !defined("ONBOARDING_SECRET") ||
    ONBOARDING_SECRET === "" ||
    !hash_equals(ONBOARDING_SECRET, $onboardingSecret)
) {
    http_response_code(403);
    echo json_encode([
        "status" => false,
        "message" => "Not authorized to create a restaurant."
    ]);
    exit;
}

$restaurantName = trim($data["restaurantName"] ?? "");
$restaurantCode = trim($data["restaurantCode"] ?? "");
$dealerType     = trim($data["dealerType"] ?? "");
// Must match a real template class/file name exactly, e.g. "Restaurant_1Bill"
// (restaurant_api/reports/templates/Restaurant_1Bill.php) - reports/
// generate_report.php and generate_thermal.php use this value directly as
// both a class name and a file path, and file lookups are case-sensitive
// on the live (Linux) server even though PHP class names are not.
$reportTemplate = trim($data["reportTemplate"] ?? "") ?: "Restaurant_1Bill";

$mobile1 = trim($data["mobile1"] ?? "");
$mobile2 = trim($data["mobile2"] ?? "");
$phone   = trim($data["phone"] ?? "");
$email   = trim($data["email"] ?? "");
$website = trim($data["website"] ?? "");

$address1 = trim($data["address1"] ?? "");
$address2 = trim($data["address2"] ?? "");
$city     = trim($data["city"] ?? "");
$state    = trim($data["state"] ?? "");
$country  = trim($data["country"] ?? "");
$pincode  = trim($data["pincode"] ?? "");

$gstNo   = trim($data["gstNo"] ?? "");
$panNo   = trim($data["panNo"] ?? "");
$fssaiNo = trim($data["fssaiNo"] ?? "");

// First Admin account for this restaurant - without this nobody could log
// in to create staff afterwards, since create_user.php requires an
// authenticated Admin and explicitly can't create the "Admin" role itself.
$adminUsername = trim($data["adminUsername"] ?? "");
$adminPassword = trim($data["adminPassword"] ?? "");

/*
|--------------------------------------------------------------------------
| Validation
|--------------------------------------------------------------------------
*/

if (
    $restaurantName == "" ||
    $restaurantCode == "" ||
    $dealerType == "" ||
    $state == "" ||
    $adminUsername == "" ||
    $adminPassword == ""
) {

    echo json_encode([

        "status" => false,

        "message" => "Please fill all required fields."

    ]);

    exit;
}

// GST No. is compulsory for a Regular/Composition dealer, optional for an
// unregistered one - mirrors the same rule enforced on the form.
if (
    ($dealerType == "Regular dealer" || $dealerType == "Composition dealer") &&
    $gstNo == ""
) {

    echo json_encode([

        "status" => false,

        "message" => "GST No. is compulsory for a \"$dealerType\"."

    ]);

    exit;
}

// Nullable fields should store NULL, not an empty string, so they read
// cleanly as "not provided" wherever they're shown later.
function nullIfEmpty($value)
{
    return $value === "" ? null : $value;
}

$dealerType = nullIfEmpty($dealerType);
$mobile1    = nullIfEmpty($mobile1);
$mobile2    = nullIfEmpty($mobile2);
$phone      = nullIfEmpty($phone);
$email      = nullIfEmpty($email);
$website    = nullIfEmpty($website);
$address1   = nullIfEmpty($address1);
$address2   = nullIfEmpty($address2);
$city       = nullIfEmpty($city);
$country    = nullIfEmpty($country);
$pincode    = nullIfEmpty($pincode);
$gstNo      = nullIfEmpty($gstNo);
$panNo      = nullIfEmpty($panNo);
$fssaiNo    = nullIfEmpty($fssaiNo);

/*
|--------------------------------------------------------------------------
| Check Duplicate Restaurant Code
|--------------------------------------------------------------------------
*/

$conn->begin_transaction();

try {

    $stmt = $conn->prepare(
        "SELECT restaurantId
         FROM restaurants
         WHERE restaurantCode = ?"
    );

    if (!$stmt) {
        throw new Exception(
            "Prepare failed: " . $conn->error
        );
    }

    $stmt->bind_param("s", $restaurantCode);

    if (!$stmt->execute()) {
        throw new Exception(
            "Failed to check restaurant code: " . $stmt->error
        );
    }

    if ($stmt->get_result()->num_rows > 0) {

        $conn->rollback();

        echo json_encode([

            "status" => false,

            "message" => "This restaurant code already exists."

        ]);

        exit;
    }

    $stmt->close();

    /*
    |--------------------------------------------------------------------------
    | Insert Restaurant
    |--------------------------------------------------------------------------
    */

    $stmt = $conn->prepare(
        "INSERT INTO restaurants (
            restaurantName,
            restaurantCode,
            reportTemplate,
            isActive,
            address1,
            address2,
            city,
            state,
            country,
            pincode,
            mobile1,
            mobile2,
            phone,
            email,
            website,
            DealerType,
            GstNo,
            PanNo,
            FSSAINo
        )
        VALUES (
            ?, ?, ?, 1, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?
        )"
    );

    if (!$stmt) {
        throw new Exception(
            "Prepare failed: " . $conn->error
        );
    }

    $stmt->bind_param(
        "ssssssssssssssssss",
        $restaurantName,
        $restaurantCode,
        $reportTemplate,
        $address1,
        $address2,
        $city,
        $state,
        $country,
        $pincode,
        $mobile1,
        $mobile2,
        $phone,
        $email,
        $website,
        $dealerType,
        $gstNo,
        $panNo,
        $fssaiNo
    );

    if (!$stmt->execute()) {
        throw new Exception(
            "Failed to create restaurant: " . $stmt->error
        );
    }

    $restaurantId = $conn->insert_id;

    $stmt->close();

    /*
    |--------------------------------------------------------------------------
    | Insert First Admin
    |--------------------------------------------------------------------------
    */

    $hashedPassword = password_hash($adminPassword, PASSWORD_DEFAULT);

    $stmt = $conn->prepare(
        "INSERT INTO users (
            restaurantId,
            username,
            password,
            role,
            isActive,
            isRemoved
        )
        VALUES (
            ?, ?, ?, 'Admin', 1, 0
        )"
    );

    if (!$stmt) {
        throw new Exception(
            "Prepare failed: " . $conn->error
        );
    }

    $stmt->bind_param(
        "iss",
        $restaurantId,
        $adminUsername,
        $hashedPassword
    );

    if (!$stmt->execute()) {
        throw new Exception(
            "Failed to create admin account: " . $stmt->error
        );
    }

    $stmt->close();

    $conn->commit();

    echo json_encode([

        "status" => true,

        "message" => "Restaurant created successfully.",

        "data" => [
            "restaurantId" => $restaurantId,
            "restaurantCode" => $restaurantCode,
            "restaurantName" => $restaurantName,
        ]

    ]);

} catch (Exception $e) {

    $conn->rollback();

    apiError($e->getMessage());
}

$conn->close();
