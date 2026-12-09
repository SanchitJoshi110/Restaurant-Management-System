<?php

header("Content-Type: application/json");

include "db.php";
require_once "auth.php";
$authUser = requireAuth(["Admin"]);

$data = json_decode(file_get_contents("php://input"), true);

$restaurantId = $authUser["restaurantId"];

$settings = $data["settings"] ?? [];

$conn->begin_transaction();

try {

    $stmt = $conn->prepare(

        "UPDATE reportsettings

         SET value = ?

         WHERE styleId = ?

         AND restaurantId = ?"

    );

    foreach ($settings as $setting) {

        $styleId = intval($setting["styleId"]);

        $value = trim($setting["value"]);

        $stmt->bind_param(

            "sii",

            $value,

            $styleId,

            $restaurantId

        );

        if (!$stmt->execute()) {

            throw new Exception($stmt->error);

        }

    }

    $conn->commit();

    echo json_encode([

        "status" => true,

        "message" => "Settings updated successfully."

    ]);

}
catch (Exception $e) {

    $conn->rollback();

    apiError($e->getMessage());

}

$stmt->close();

$conn->close();

exit;

?>