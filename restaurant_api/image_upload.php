<?php

/**
 * Safe menu-image upload handling (fix C3 / RMS-003).
 *
 * Before this, add_menu_item.php / update_menu_item.php saved the uploaded
 * file under its client-supplied name and extension with no type check, so a
 * .php file could be uploaded and then executed by the web server. This
 * helper, used by both endpoints, accepts only real JPG/PNG/WebP images up to
 * 5 MB, ignores the client filename entirely, and writes a server-generated
 * name with a safe image extension. (The uploads/.htaccess also blocks code
 * execution in that folder as a second layer.)
 */

class ImageUploadException extends Exception
{
}

define("MENU_IMAGE_MAX_BYTES", 5 * 1024 * 1024); // 5 MB

/**
 * Validates and stores an uploaded menu image. Returns the stored relative
 * path (e.g. "uploads/menu_ab12...jpg"), or null when no file was uploaded
 * (so the caller keeps the existing image). Throws ImageUploadException on a
 * file that is present but invalid, so the caller can reject the request.
 *
 * @param array|null $file      one entry of $_FILES, e.g. $_FILES['image']
 * @param string     $uploadDir target directory, default "uploads/"
 */
function saveUploadedMenuImage($file, $uploadDir = "uploads/")
{
    // No file chosen - not an error; caller keeps whatever image it had.
    if (
        !is_array($file) ||
        !isset($file["error"]) ||
        $file["error"] === UPLOAD_ERR_NO_FILE
    ) {
        return null;
    }

    if ($file["error"] !== UPLOAD_ERR_OK) {
        throw new ImageUploadException("Image upload failed. Please try again.");
    }

    if (!isset($file["tmp_name"]) || !is_uploaded_file($file["tmp_name"])) {
        throw new ImageUploadException("Invalid image upload.");
    }

    if (($file["size"] ?? 0) > MENU_IMAGE_MAX_BYTES) {
        throw new ImageUploadException("Image must be 5 MB or smaller.");
    }

    // Trust the actual file contents, not the name or the sent MIME type.
    $info = @getimagesize($file["tmp_name"]);

    $allowed = [
        IMAGETYPE_JPEG => "jpg",
        IMAGETYPE_PNG  => "png",
        IMAGETYPE_WEBP => "webp",
    ];

    if ($info === false || !isset($allowed[$info[2]])) {
        throw new ImageUploadException("Only JPG, PNG or WebP images are allowed.");
    }

    $ext = $allowed[$info[2]];

    if (!is_dir($uploadDir) && !mkdir($uploadDir, 0755, true) && !is_dir($uploadDir)) {
        throw new ImageUploadException("Could not store the image.");
    }

    // Server-generated name; the client's filename/extension is never used.
    $fileName = "menu_" . bin2hex(random_bytes(16)) . "." . $ext;
    $targetPath = rtrim($uploadDir, "/") . "/" . $fileName;

    if (!move_uploaded_file($file["tmp_name"], $targetPath)) {
        throw new ImageUploadException("Could not store the image.");
    }

    return $targetPath;
}
