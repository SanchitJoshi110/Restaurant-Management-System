<?php

header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");

require_once "db.php";
require_once "trusted_time.php";

/*
|--------------------------------------------------------------------------
| Shift Timing Helpers
|--------------------------------------------------------------------------
|
| Shifts are stored (save_staff_shifts.php) as 24hr "H:mm - H:mm" strings,
| the same format user_form_screen.dart's shift selectors save/load. A
| staff member can have several shifts (split shifts); logging in during
| any one of them is enough.
*/

/** Converts a stored 24hr "H:mm" into minutes since midnight, or null if malformed. */
function shiftTimeToMinutes($time)
{
	$parts = explode(":", trim($time));

	if (count($parts) < 2) {
		return null;
	}

	return ((int)$parts[0]) * 60 + (int)$parts[1];
}

/** True if the current trusted time (see trusted_time.php) falls inside
 *  any of $shifts. Handles an overnight shift (e.g. "22:00 - 06:00")
 *  wrapping past midnight.
 *
 *  Deliberately uses trustedNow() rather than date()/this server's own
 *  clock - neither this host's clock nor a staff member's device clock
 *  should be able to move a shift window by being wrong or tampered with. */
function isWithinAnyShift($shifts)
{
	$now = trustedNow();
	$nowMinutes = ((int)$now->format('H')) * 60 + (int)$now->format('i');

	foreach ($shifts as $shift) {
		$sides = array_map('trim', explode(" - ", $shift));

		if (count($sides) !== 2) {
			continue;
		}

		$start = shiftTimeToMinutes($sides[0]);
		$end = shiftTimeToMinutes($sides[1]);

		if ($start === null || $end === null) {
			continue;
		}

		if ($start <= $end) {
			if ($nowMinutes >= $start && $nowMinutes <= $end) {
				return true;
			}
		} else {
			// Overnight shift - "within" means at/after the start OR
			// at/before the end, since it spans midnight.
			if ($nowMinutes >= $start || $nowMinutes <= $end) {
				return true;
			}
		}
	}

	return false;
}

/** Formats a stored 24hr "H:mm" as "h:mm AM/PM" for the login error message. */
function formatShiftTime($time24)
{
	$parts = explode(":", trim($time24));
	$hour = (int)($parts[0] ?? 0);
	$minute = isset($parts[1]) ? (int)$parts[1] : 0;

	$ampm = $hour >= 12 ? "PM" : "AM";
	$hour12 = $hour % 12;
	if ($hour12 === 0) {
		$hour12 = 12;
	}

	return sprintf("%d:%02d %s", $hour12, $minute, $ampm);
}

/** Formats a stored "H:mm - H:mm" shift as "h:mm AM/PM - h:mm AM/PM". */
function formatShiftRange($shift)
{
	$sides = array_map('trim', explode(" - ", $shift));

	if (count($sides) !== 2) {
		return $shift;
	}

	return formatShiftTime($sides[0]) . " - " . formatShiftTime($sides[1]);
}

$data = json_decode(file_get_contents("php://input"), true);

$username = $data['username'] ?? '';
$password = $data['password'] ?? '';
$role = $data['role'] ?? '';
$restaurantCode = $data['restaurantCode'] ?? '';

$restaurantStmt = $conn->prepare(

    "SELECT restaurantId

     FROM restaurants

     WHERE
        restaurantCode = ?
        AND isActive = 1"

);

$restaurantStmt->bind_param(
    "s",
    $restaurantCode
);

$restaurantStmt->execute();

$restaurantResult =
    $restaurantStmt->get_result();

if ($restaurantResult->num_rows == 0) {

    // Same generic message as a wrong username/password below, so the login
    // can't be used to probe which restaurant codes exist (fix L1 / RMS-021).
    echo json_encode([

        "status" => false,

        "message" =>
            "Invalid credentials"
    ]);

    exit;
}

$restaurant =
    $restaurantResult->fetch_assoc();

$restaurantId =
    $restaurant['restaurantId'];

$sql = "SELECT * FROM users WHERE username = ? AND role = ? AND restaurantId = ? AND isActive = 1 AND isRemoved = 0";
$stmt = $conn->prepare($sql);
$stmt->bind_param("ssi", $username, $role, $restaurantId);
$stmt->execute();
$result = $stmt->get_result();

$user = $result->num_rows > 0 ? $result->fetch_assoc() : null;

if ($user && password_verify($password, $user['password'])) {

	/*
	|--------------------------------------------------------------------------
	| Shift Timing Lock
	|--------------------------------------------------------------------------
	|
	| Admin accounts have no shift section in the app (see user_form_screen's
	| isEditingAdmin) and are never restricted. A staff member with no
	| shifts saved yet is also let through - shift timings are opt-in per
	| user, not a default-deny, so an account created before this feature
	| (or an Admin who simply hasn't set shifts yet) still logs in normally.
	*/

	if ($user['role'] !== 'Admin') {

		$shiftStmt = $conn->prepare(
			"SELECT detail FROM mp_registry
			 WHERE restaurantId = ? AND regId = 'ShiftID' AND description = ?"
		);
		$shiftStmt->bind_param("is", $restaurantId, $user['username']);
		$shiftStmt->execute();
		$shiftResult = $shiftStmt->get_result();

		$shifts = [];
		while ($row = $shiftResult->fetch_assoc()) {
			$shifts[] = $row['detail'];
		}
		$shiftStmt->close();

		if (!empty($shifts) && !isWithinAnyShift($shifts)) {
			echo json_encode([
				"status" => false,
				"message" => "You can only log in during your shift timings (" .
					implode(", ", array_map('formatShiftRange', $shifts)) . ")."
			]);
			exit;
		}
	}

	$restaurantStmt = $conn->prepare(

		"SELECT

			restaurantName,

			restaurantCode

		 FROM restaurants

		 WHERE restaurantId = ?"
	);

	$restaurantStmt->bind_param(
		"i",
		$user['restaurantId']
	);

	$restaurantStmt->execute();

	$restaurant =
		$restaurantStmt
			->get_result()
			->fetch_assoc();

	/*
	|--------------------------------------------------------------------------
	| Issue Auth Token ("login wristband")
	|--------------------------------------------------------------------------
	*/

	$token = bin2hex(random_bytes(32));
	$expiresAt = trustedNow()->modify("+24 hours")->format("Y-m-d H:i:s");

	$tokenStmt = $conn->prepare(
		"INSERT INTO auth_tokens
			(token, userId, restaurantId, role, expiresAt)
		 VALUES (?, ?, ?, ?, ?)"
	);

	$tokenStmt->bind_param(
		"siiss",
		$token,
		$user['userId'],
		$user['restaurantId'],
		$user['role'],
		$expiresAt
	);

	$tokenStmt->execute();

		echo json_encode([

			"status" => true,

			"message" => "Login successful",

			"data" => [

				"id" =>
					$user['userId'],

				"username" =>
					$user['username'],

				"role" =>
					$user['role'],

				"restaurantId" =>
					$user['restaurantId'],

				"restaurantName" =>
					$restaurant['restaurantName'],

				"restaurantCode" =>
					$restaurant['restaurantCode'],

				"token" =>
					$token,
			]
		]);
} else {
    echo json_encode([
        "status" => false,
        "message" => "Invalid credentials"
    ]);
}

$conn->close();
