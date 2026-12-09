<?php

header("Content-Type: application/json");

include "db.php";
require_once "auth.php";
$authUser = requireAuth(["Admin"]);

$data = json_decode(file_get_contents("php://input"), true);

$restaurantId = $authUser["restaurantId"];

$name = trim($data["name"] ?? "");

$password = trim($data["password"] ?? "");

$role = trim($data["role"] ?? "");

$mobile = trim($data["mobile"] ?? "");

/*
|--------------------------------------------------------------------------
| Validation
|--------------------------------------------------------------------------
*/

if (
    $name == "" ||
    $password == "" ||
    $role == "" ||
    $mobile == ""
)
{
    echo json_encode([

        "status" => false,

        "message" => "Please fill all fields."

    ]);

    exit;
}

$allowedRoles = [

    "Cashier",

    "Waiter",

    "Chef"

];

if (!in_array($role, $allowedRoles))
{

    echo json_encode([

        "status" => false,

        "message" => "Invalid role."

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
     AND username = ?"
);

$stmt->bind_param(

    "is",

    $restaurantId,

    $name

);

$stmt->execute();

$result = $stmt->get_result();

if ($result->num_rows > 0)
{

    echo json_encode([

        "status" => false,

        "message" => "User already exists."

    ]);

    exit;

}

$stmt->close();

/*
|--------------------------------------------------------------------------
| Hash Password
|--------------------------------------------------------------------------
*/

$hashedPassword = password_hash($password, PASSWORD_DEFAULT);

/*
|--------------------------------------------------------------------------
| Insert User
|--------------------------------------------------------------------------
*/

$stmt = $conn->prepare(

    "INSERT INTO users
    (
        restaurantId,
        username,
        password,
        role,
        mobile,
		isActive,
		isRemoved
    )
    VALUES
    (
        ?, ?, ?, ?, ?, 1, 0
    )"

);

$stmt->bind_param(

    "issss",

    $restaurantId,

    $name,

    $hashedPassword,

    $role,

    $mobile

);

if($stmt->execute())
{

    echo json_encode([

        "status" => true,

        "message" => "User created successfully.",

        "userId" => $conn->insert_id

    ]);

}
else
{

    apiError($stmt->error);

}

$stmt->close();

$conn->close();

?>