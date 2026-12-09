<?php

header("Content-Type: application/json");

include "db.php";
require_once "auth.php";
$authUser = requireAuth(["Admin"]);

$data = json_decode(file_get_contents("php://input"), true);

$restaurantId = $authUser["restaurantId"];

$userId = intval($data["userId"] ?? 0);

$username = trim($data["username"] ?? "");

$password = trim($data["password"] ?? "");

$role = trim($data["role"] ?? "");

$mobile = trim($data["mobile"] ?? "");

/*
|--------------------------------------------------------------------------
| Validation
|--------------------------------------------------------------------------
*/

if (
    $userId <= 0 ||
    $username == "" ||
    $role == "" ||
    $mobile == ""
)
{
    echo json_encode([
        "status" => false,
        "message" => "Please fill all required fields."
    ]);
    exit;
}

/*
|--------------------------------------------------------------------------
| Validate Role
|--------------------------------------------------------------------------
*/

$allowedRoles = [

    "Admin",

    "Cashier",

    "Waiter",

    "Chef"

];

if(!in_array($role, $allowedRoles))
{

    echo json_encode([

        "status" => false,

        "message" => "Invalid role."

    ]);

    exit;

}

/*
|--------------------------------------------------------------------------
| Admin Role Is Fixed
|--------------------------------------------------------------------------
|
| Admin accounts are only ever created via restaurant onboarding
| (create_restaurant.php) - this endpoint may update an existing Admin's
| username/password, but must never promote a Cashier/Waiter/Chef to
| Admin, nor demote the Admin account away from Admin.
*/

$existingRoleStmt = $conn->prepare(
    "SELECT role, username
     FROM users
     WHERE restaurantId = ?
       AND userId = ?"
);

$existingRoleStmt->bind_param("ii", $restaurantId, $userId);
$existingRoleStmt->execute();
$existingUser = $existingRoleStmt->get_result()->fetch_assoc();
$existingRoleStmt->close();

if (!$existingUser) {

    echo json_encode([

        "status" => false,

        "message" => "User not found."

    ]);

    exit;
}

if (($existingUser["role"] === "Admin") !== ($role === "Admin")) {

    echo json_encode([

        "status" => false,

        "message" => "Admin role cannot be changed."

    ]);

    exit;
}

/*
|--------------------------------------------------------------------------
| Check Duplicate Username
|--------------------------------------------------------------------------
*/

$stmt = $conn->prepare(

    "SELECT userId
     FROM users
     WHERE restaurantId = ?
       AND username = ?
       AND userId <> ?"

);

$stmt->bind_param(

    "isi",

    $restaurantId,

    $username,

    $userId

);

$stmt->execute();

$result = $stmt->get_result();

if($result->num_rows > 0)
{

    echo json_encode([

        "status" => false,

        "message" => "Username already exists."

    ]);

    exit;

}

$stmt->close();

/*
|--------------------------------------------------------------------------
| Update User
|--------------------------------------------------------------------------
*/

if($password == "")
{

    $stmt = $conn->prepare(

        "UPDATE users
         SET
            username = ?,
            role = ?,
            mobile = ?
         WHERE
            restaurantId = ?
         AND
            userId = ?"

    );

    $stmt->bind_param(

        "sssii",

        $username,

        $role,

        $mobile,

        $restaurantId,

        $userId

    );

}
else
{

    $hashedPassword = password_hash($password, PASSWORD_DEFAULT);

    $stmt = $conn->prepare(

        "UPDATE users
         SET
            username = ?,
            password = ?,
            role = ?,
            mobile = ?
         WHERE
            restaurantId = ?
         AND
            userId = ?"

    );

    $stmt->bind_param(

        "ssssii",

        $username,

        $hashedPassword,

        $role,

        $mobile,

        $restaurantId,

        $userId

    );

}

if($stmt->execute())
{

    // Keep any mp_registry rows keyed by this user's old username (e.g.
    // ShiftID shift entries) pointing at the right person after a rename -
    // mp_registry has no userId column, so without this the old rows
    // would silently stop being found.
    if ($existingUser["username"] !== $username) {

        $cascadeStmt = $conn->prepare(
            "UPDATE mp_registry
             SET description = ?
             WHERE restaurantId = ?
               AND regId = 'ShiftID'
               AND description = ?"
        );

        $cascadeStmt->bind_param(
            "sis",
            $username,
            $restaurantId,
            $existingUser["username"]
        );

        $cascadeStmt->execute();
        $cascadeStmt->close();
    }

    echo json_encode([

        "status" => true,

        "message" => "User updated successfully."

    ]);

}
else
{

    apiError($stmt->error);

}

$stmt->close();

$conn->close();

?>