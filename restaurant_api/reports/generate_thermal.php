<?php

include "../db.php";
require_once "../auth.php";
require_once "template_resolver.php";
$authUser = requireAuth(["Cashier", "Admin"]);

$docId = intval($_GET["DocId"] ?? 0);

$stmt = $conn->prepare("
    SELECT b.restaurantId,
           r.reportTemplate
    FROM billMain b
    INNER JOIN restaurants r
        ON b.restaurantId = r.restaurantId
    WHERE b.DocId = ?
");

if (!$stmt) {
    apiError($conn->error);
    exit;
}

$stmt->bind_param("i", $docId);

$stmt->execute();

$result = $stmt->get_result();

$template = $result->fetch_assoc();

if (!$template) {
    die("No record returned.");
}

if ((int)$template["restaurantId"] !== $authUser["restaurantId"]) {
    http_response_code(403);
    die("Forbidden.");
}

/*
|--------------------------------------------------------------------------
| Thermal Template Name
|--------------------------------------------------------------------------
*/

$class = str_replace(
    "Bill",
    "Thermal",
    $template["reportTemplate"]
);

$file = resolveTemplateFile(__DIR__ . "/templates", $class);

if ($file === null) {
    die("Thermal template not found.");
}

require_once $file;

// $class keeps the stored (possibly differently-cased) name - PHP class
// lookup is case-insensitive, so this still resolves to the class the
// resolved $file just declared.
$report = new $class($conn, $docId);

$report->render();