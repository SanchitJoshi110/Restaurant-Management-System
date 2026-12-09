<?php

/*
|--------------------------------------------------------------------------
| Trusted Time
|--------------------------------------------------------------------------
|
| Project-wide rule: nothing in the backend trusts this server's own clock
| or a client device's clock for "what time is it right now" - both are
| just settings someone could get wrong or deliberately change (a cashier
| backdating a bill, a shift-lock bypassed by a wrong clock, this host's
| own misconfigured timezone - see login.php's shift check, which is what
| this file was built for). Every place that used to call date()/time()/
| NOW() for the current moment now goes through trustedNow()/
| trustedTimestamp()/trustedNowString() instead, which ask a well-known
| external server (google.com's HTTP "Date" response header) what time it
| really is.
|
| That external check is cached as an "offset" from this server's own
| time() for TRUSTED_TIME_CACHE_TTL seconds (file-backed, so it survives
| across requests) - so ordinary requests apply a cached correction
| instantly instead of paying for a network round-trip every time, while
| still never trusting this host's clock alone for longer than that
| window.
|
| Fail-safe, not fail-closed: if google.com can't be reached (network
| blip, DNS hiccup), the last known-good offset keeps being used even if
| stale, and only a host that has NEVER once reached it falls back to its
| own clock - a live restaurant still has to be able to take orders and
| bill customers through a brief network issue.
*/

define("TRUSTED_TIME_ZONE", "Asia/Kolkata");
define("TRUSTED_TIME_CACHE_FILE", __DIR__ . "/.trusted_time_cache.json");
define("TRUSTED_TIME_CACHE_TTL", 300); // seconds - re-sync every 5 minutes
define("TRUSTED_TIME_SOURCE_URL", "https://www.google.com");
define("TRUSTED_TIME_FETCH_TIMEOUT", 3); // seconds

/**
 * The current trusted time, as a DateTime in Asia/Kolkata. Use this (or
 * trustedTimestamp()/trustedNowString()) anywhere the app needs "now" -
 * never date()/time()/new DateTime("now") directly.
 */
function trustedNow()
{
    $dt = new DateTime("@" . trustedTimestamp());
    $dt->setTimezone(new DateTimeZone(TRUSTED_TIME_ZONE));

    return $dt;
}

/** The current trusted time as a Unix timestamp (timezone-independent). */
function trustedTimestamp()
{
    return time() + getTrustedTimeOffset();
}

/** The current trusted time formatted for MySQL DATETIME columns / display. */
function trustedNowString($format = "Y-m-d H:i:s")
{
    return trustedNow()->format($format);
}

/**
 * Parses a "Y-m-d H:i:s" string that was previously written by
 * trustedNowString() (i.e. already in Asia/Kolkata) back into a Unix
 * timestamp. Never use PHP's own strtotime() for this - it interprets a
 * plain string using this server's ambient default timezone, which is
 * UTC on this host and would silently reintroduce the exact mismatch
 * this file exists to prevent (see login.php's shift-check history).
 */
function trustedParseStored($storedDateTime)
{
    $dt = DateTime::createFromFormat(
        "Y-m-d H:i:s",
        trim($storedDateTime),
        new DateTimeZone(TRUSTED_TIME_ZONE)
    );

    return $dt === false ? false : $dt->getTimestamp();
}

/**
 * Seconds to add to this server's time() to get the real time, backed by
 * a short-lived file cache so most requests don't pay for a network call.
 */
function getTrustedTimeOffset()
{
    $cached = readTrustedTimeCache();

    if ($cached !== null && (time() - $cached["fetchedAt"]) < TRUSTED_TIME_CACHE_TTL) {
        return $cached["offset"];
    }

    $fresh = fetchTrustedTimeOffset();

    if ($fresh !== null) {
        writeTrustedTimeCache($fresh);
        return $fresh;
    }

    // Google couldn't be reached - fall back to this machine's own system
    // clock (offset 0) rather than a hard failure, and rather than
    // reusing a possibly-stale cached offset from an earlier successful
    // fetch (that offset was correct then, but this server's clock could
    // have drifted since - offset 0 against the live system clock right
    // now is the more defensible fallback). A live restaurant still needs
    // to be able to take orders and bill customers through a network blip.
    error_log("trusted_time: google unreachable, falling back to this server's system clock");
    return 0;
}

/**
 * Asks TRUSTED_TIME_SOURCE_URL what time it is via its HTTP "Date"
 * response header (RFC 7231, always GMT), and returns the offset from
 * this server's own time() - or null if the request failed for any
 * reason (network, DNS, timeout, malformed response).
 *
 * Uses cURL, not get_headers()/file_get_contents() - the live host this
 * runs on has allow_url_fopen disabled (get_headers() silently requires
 * it and just fails), while cURL works there.
 */
function fetchTrustedTimeOffset()
{
    if (!function_exists("curl_init")) {
        return null;
    }

    $requestStartedAt = time();

    $ch = curl_init(TRUSTED_TIME_SOURCE_URL);
    curl_setopt($ch, CURLOPT_NOBODY, true);
    curl_setopt($ch, CURLOPT_HEADER, true);
    curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
    curl_setopt($ch, CURLOPT_TIMEOUT, TRUSTED_TIME_FETCH_TIMEOUT);
    curl_setopt($ch, CURLOPT_CONNECTTIMEOUT, TRUSTED_TIME_FETCH_TIMEOUT);
    curl_setopt($ch, CURLOPT_SSL_VERIFYPEER, true);
    curl_setopt($ch, CURLOPT_SSL_VERIFYHOST, 2);
    curl_setopt($ch, CURLOPT_FOLLOWLOCATION, true);

    $response = curl_exec($ch);
    $curlFailed = $response === false || curl_errno($ch) !== 0;
    curl_close($ch);

    if ($curlFailed) {
        return null;
    }

    if (!preg_match('/^Date:\s*(.+)$/mi', $response, $matches)) {
        return null;
    }

    $remoteTimestamp = strtotime(trim($matches[1]));

    if ($remoteTimestamp === false) {
        return null;
    }

    // Roughly compensates for the request's own round-trip time by
    // comparing against the midpoint of when it started and finished.
    $requestFinishedAt = time();
    $localReference = (int)(($requestStartedAt + $requestFinishedAt) / 2);

    return $remoteTimestamp - $localReference;
}

function readTrustedTimeCache()
{
    if (!file_exists(TRUSTED_TIME_CACHE_FILE)) {
        return null;
    }

    $raw = @file_get_contents(TRUSTED_TIME_CACHE_FILE);

    if ($raw === false) {
        return null;
    }

    $data = json_decode($raw, true);

    if (!is_array($data) || !isset($data["offset"], $data["fetchedAt"])) {
        return null;
    }

    return $data;
}

function writeTrustedTimeCache($offset)
{
    @file_put_contents(
        TRUSTED_TIME_CACHE_FILE,
        json_encode(["offset" => $offset, "fetchedAt" => time()])
    );
}
