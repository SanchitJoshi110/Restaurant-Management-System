<?php

header("Content-Type: application/json");

include "db.php";
require_once "auth.php";
$authUser = requireAuth(["Admin"]);

$data = json_decode(file_get_contents("php://input"), true) ?? [];

$restaurantId = $authUser["restaurantId"];

// Pagination is opt-in - only activates when the caller sends
// "page"/"pageSize", so any other caller keeps getting the full list.
$isPaged = isset($data['page']) || isset($data['pageSize']);

$page = intval($data["page"] ?? 1);
if ($page < 1) {
    $page = 1;
}

$pageSize = intval($data["pageSize"] ?? 50);
if ($pageSize < 1) {
    $pageSize = 50;
}

$offset = ($page - 1) * $pageSize;

$sql =
    "SELECT
        userId,
        username,
        role,
        mobile,
        createdAt,
        isActive
    FROM users
    WHERE restaurantId = ? AND isRemoved = 0
      AND role IN ('Admin','Cashier','Waiter','Chef')
    ORDER BY role, username, userId";

if ($isPaged) {
    $sql .= " LIMIT ? OFFSET ?";
}

$stmt = $conn->prepare($sql);

if ($isPaged) {
    $stmt->bind_param("iii", $restaurantId, $pageSize, $offset);
} else {
    $stmt->bind_param("i", $restaurantId);
}

$stmt->execute();

$result = $stmt->get_result();

$users = [];

while($row = $result->fetch_assoc())
{
    $users[] = $row;
}

$stmt->close();

// Shift timings (see save_staff_shifts.php/get_staff_shifts.php) for every
// user on this page, fetched in one query keyed by username rather than
// one query per user - mp_registry has no userId column, so username is
// what ties a shift row back to a specific staff member.
$usernames = array_column($users, "username");

$shiftsByUsername = [];

if (!empty($usernames)) {
    $placeholders = implode(",", array_fill(0, count($usernames), "?"));

    $shiftStmt = $conn->prepare(
        "SELECT description AS username, detail
         FROM mp_registry
         WHERE restaurantId = ? AND regId = 'ShiftID'
           AND description IN ($placeholders)
         ORDER BY id ASC"
    );

    $shiftStmt->bind_param(
        "i" . str_repeat("s", count($usernames)),
        $restaurantId,
        ...$usernames
    );

    $shiftStmt->execute();
    $shiftResult = $shiftStmt->get_result();

    while ($row = $shiftResult->fetch_assoc()) {
        $shiftsByUsername[$row["username"]][] = $row["detail"];
    }

    $shiftStmt->close();
}

foreach ($users as &$user) {
    $user["shifts"] = $shiftsByUsername[$user["username"]] ?? [];
}
unset($user);

$response = [

    "status" => true,

    "data" => $users

];

if ($isPaged) {

    $countStmt = $conn->prepare(
        "SELECT COUNT(*) AS total
         FROM users
         WHERE restaurantId = ? AND isRemoved = 0
           AND role IN ('Admin','Cashier','Waiter','Chef')"
    );

    $countStmt->bind_param("i", $restaurantId);
    $countStmt->execute();

    $response["page"] = $page;
    $response["pageSize"] = $pageSize;
    $response["totalUsers"] =
        (int)$countStmt->get_result()
            ->fetch_assoc()["total"];

    $countStmt->close();
}

echo json_encode($response);

$conn->close();

?>