<?php

/**
 * restaurants.reportTemplate is meant to match a template class/file name
 * exactly (e.g. "Restaurant_1Bill"), but PHP class name resolution is
 * case-insensitive while the live server's filesystem is case-sensitive -
 * a case typo in that column (e.g. "restaurant_1Bill") silently breaks
 * file_exists()/require_once() even though it looks harmless, producing a
 * "Template not found" text response instead of a PDF (which then shows
 * up client-side as a corrupt/empty print preview). This resolves the
 * requested name against the actual files on disk case-insensitively, so
 * a stored value that only differs by case still finds its template.
 *
 * Returns the real file path, or null if no case-insensitive match exists.
 */
function resolveTemplateFile($templatesDir, $requestedName)
{
    $exactPath = rtrim($templatesDir, "/") . "/" . $requestedName . ".php";

    if (file_exists($exactPath)) {
        return $exactPath;
    }

    foreach (glob(rtrim($templatesDir, "/") . "/*.php") as $path) {
        if (strcasecmp(basename($path, ".php"), $requestedName) === 0) {
            return $path;
        }
    }

    return null;
}
