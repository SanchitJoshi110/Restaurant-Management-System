<?php

header("Content-Type: application/json");
require_once "db.php";
require_once "config.php";
require_once "auth.php";

// Hybrid endpoint: called by logged-in staff (waiter/chef/cashier browsing
// the menu) AND by the unauthenticated customer self-order flow. When a
// token is present, its restaurantId is used instead of the request
// body's; when absent, falls back to the body value so the customer flow
// keeps working.
$authUser = optionalAuth(["Waiter", "Chef", "Cashier", "Admin"]);

$data = json_decode(
    file_get_contents("php://input"),
    true
);

$restaurant_id = $authUser["restaurantId"]
    ?? ($data['restaurantId'] ?? null);

if (!$restaurant_id) {

    echo json_encode([

        "status" => false,

        "message" =>
            "Restaurant ID required"
    ]);

    exit;
}

// Pagination is opt-in: the waiter/customer ordering screens rely on
// getting the full menu in one call, so paging only activates when the
// caller explicitly sends "page"/"pageSize" (e.g. the admin menu list).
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

// Search is opt-in via the same "search" body field the admin menu list
// sends alongside page/pageSize - the waiter/customer ordering screens
// never send it, so they're unaffected.
$search = trim($data['search'] ?? '');
$hasSearch = $search !== '';

// Category filter is opt-in the same way - only the admin menu list's
// category dropdown sends it.
$categoryId = intval($data['categoryId'] ?? 0);
$hasCategoryFilter = $categoryId > 0;

// itemType filter is opt-in - 'F' (Finished Goods) or 'R' (Raw Material).
// The waiter/customer ordering screens (MenuService.getMenu()) always pass
// 'F' explicitly, since raw materials aren't orderable menu items; Stock
// Management's raw-material picker passes 'R'; the admin's general
// View/Edit Menu list omits it entirely to show both types.
$itemType = trim($data['itemType'] ?? '');
$hasItemTypeFilter = in_array($itemType, ["R", "F"], true);

$sql = "

SELECT

    m.itemId,

    m.itemName,

	m.category AS categoryId,

	c.categName AS category,

    m.dineinPrice,

	m.dineinPriceH,

    m.takeawayPrice,

	m.takeawayPriceH,

    m.image,

	m.isAvailable,

	m.discount,

	m.isNonVeg,

	m.TaxPer AS taxPer,

	m.itemType,

    c.displayOrder

FROM menu_items m

LEFT JOIN menu_categories c

    ON m.category = c.categId

    AND c.restaurantId = m.restaurantId

WHERE

	m.restaurantId = ?";

if ($hasSearch) {
    $sql .= " AND m.itemName LIKE ?";
}

if ($hasCategoryFilter) {
    $sql .= " AND m.category = ?";
}

if ($hasItemTypeFilter) {
    $sql .= " AND m.itemType = ?";
}

$sql .= "

ORDER BY

    c.displayOrder ASC,

    m.itemName ASC,

    m.itemId ASC";

if ($isPaged) {
    $sql .= " LIMIT ? OFFSET ?";
}

$stmt =
    $conn->prepare($sql);

$types = "i";
$params = [$restaurant_id];

if ($hasSearch) {
    $types .= "s";
    $params[] = "%$search%";
}

if ($hasCategoryFilter) {
    $types .= "i";
    $params[] = $categoryId;
}

if ($hasItemTypeFilter) {
    $types .= "s";
    $params[] = $itemType;
}

if ($isPaged) {
    $types .= "ii";
    $params[] = $pageSize;
    $params[] = $offset;
}

$stmt->bind_param($types, ...$params);

$stmt->execute();

$result =
    $stmt->get_result();

$items = [];

while ($row = $result->fetch_assoc()) {

    if ($row["image"]) {
			
		$row["image"] =
			BASE_URL .
			$row["image"];

    } else {

        $row["image"] = null;
    }

    $items[] = $row;
}

$response = [

    "status" => true,

    "data" => $items
];

if ($isPaged) {

    $countSql = "SELECT COUNT(*) AS total
         FROM menu_items
         WHERE restaurantId = ?";

    if ($hasSearch) {
        $countSql .= " AND itemName LIKE ?";
    }

    if ($hasCategoryFilter) {
        $countSql .= " AND category = ?";
    }

    $countStmt = $conn->prepare($countSql);

    $countTypes = "i";
    $countParams = [$restaurant_id];

    if ($hasSearch) {
        $countTypes .= "s";
        $countParams[] = "%$search%";
    }

    if ($hasCategoryFilter) {
        $countTypes .= "i";
        $countParams[] = $categoryId;
    }

    $countStmt->bind_param($countTypes, ...$countParams);

    $countStmt->execute();

    $response["page"] = $page;
    $response["pageSize"] = $pageSize;
    $response["totalItems"] =
        (int)$countStmt->get_result()
            ->fetch_assoc()["total"];

    $countStmt->close();
}

echo json_encode($response);

$conn->close();