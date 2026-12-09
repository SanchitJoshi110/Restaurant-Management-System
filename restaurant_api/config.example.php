<?php

// Template for local server configuration.
//
// Copy this file to "config.local.php" (in this same folder) and fill in
// the real values for your environment. config.local.php is not committed
// to version control - each developer/deployment keeps its own copy.

define("DB_HOST", "localhost");
define("DB_USER", "root");
define("DB_PASSWORD", "");
define("DB_NAME", "rsmc");

// Address this server is reachable at, used to build absolute URLs (e.g.
// menu item image links) returned to the Flutter app.
define("BASE_URL", "http://YOUR_SERVER_IP:8080/restaurant_api/");

// Operator secret required to create (onboard) a new restaurant. The app's
// "Create Restaurant" password box sends what's typed; create_restaurant.php
// only proceeds if it matches this value. Set a strong, private value here -
// onboarding is DISABLED while this is empty. (fix M4 / RMS-016)
define("ONBOARDING_SECRET", "");
