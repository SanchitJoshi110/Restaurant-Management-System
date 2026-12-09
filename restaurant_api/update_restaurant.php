<?php

header("Content-Type: application/json");
require_once "db.php";
require_once "auth.php";
$authUser = requireAuth(["Admin"]);

// restaurantId comes from the authenticated Admin's own token - never from
// the request body - so an Admin can only ever edit their own restaurant.
// restaurantCode is also intentionally not editable here (it's the
// permanent login identifier for this restaurant).
$restaurantId = $authUser["restaurantId"];

$data = json_decode(file_get_contents("php://input"), true);

$restaurantName = trim($data["restaurantName"] ?? "");
$dealerType     = trim($data["dealerType"] ?? "");
$reportTemplate = trim($data["reportTemplate"] ?? "") ?: "Restaurant_1Bill";

$mobile1 = trim($data["mobile1"] ?? "");
$mobile2 = trim($data["mobile2"] ?? "");
$phone   = trim($data["phone"] ?? "");
$email   = trim($data["email"] ?? "");
$website = trim($data["website"] ?? "");

// The restaurant's own UPI ID (VPA) - used to build the static UPI
// deep-link QR shown to customers at billing time (see
// lib/widgets/dialogs/upi_payment_dialog.dart). No format validation
// beyond trimming - a malformed VPA just means the customer's UPI app
// rejects the QR, not a security concern.
$upiId = trim($data["upiId"] ?? "");

$address1 = trim($data["address1"] ?? "");
$address2 = trim($data["address2"] ?? "");
$city     = trim($data["city"] ?? "");
$state    = trim($data["state"] ?? "");
$country  = trim($data["country"] ?? "");
$pincode  = trim($data["pincode"] ?? "");

$gstNo   = trim($data["gstNo"] ?? "");
$panNo   = trim($data["panNo"] ?? "");
$fssaiNo = trim($data["fssaiNo"] ?? "");

/*
|--------------------------------------------------------------------------
| Validation - mirrors create_restaurant.php's rules
|--------------------------------------------------------------------------
*/

if (
    $restaurantName == "" ||
    $dealerType == "" ||
    $state == ""
) {

    echo json_encode([

        "status" => false,

        "message" => "Please fill all required fields."

    ]);

    exit;
}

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

function nullIfEmpty($value)
{
    return $value === "" ? null : $value;
}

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
$upiId      = nullIfEmpty($upiId);

try {

    $stmt = $conn->prepare(
        "UPDATE restaurants
         SET
            restaurantName = ?,
            reportTemplate = ?,
            address1 = ?,
            address2 = ?,
            city = ?,
            state = ?,
            country = ?,
            pincode = ?,
            mobile1 = ?,
            mobile2 = ?,
            phone = ?,
            email = ?,
            website = ?,
            DealerType = ?,
            GstNo = ?,
            PanNo = ?,
            FSSAINo = ?,
            upiId = ?
         WHERE restaurantId = ?"
    );

    if (!$stmt) {
        throw new Exception("Prepare failed: " . $conn->error);
    }

    $stmt->bind_param(
        "ssssssssssssssssssi",
        $restaurantName,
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
        $fssaiNo,
        $upiId,
        $restaurantId
    );

    if (!$stmt->execute()) {
        throw new Exception("Failed to update restaurant: " . $stmt->error);
    }

    $stmt->close();

    echo json_encode([

        "status" => true,

        "message" => "Restaurant updated successfully.",

        "data" => [
            "restaurantId" => $restaurantId,
            "restaurantName" => $restaurantName,
        ]

    ]);

} catch (Exception $e) {

    apiError($e->getMessage());
}

$conn->close();
