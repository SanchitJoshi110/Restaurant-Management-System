# restaurant_management

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Configuration

### Flutter app — server address

The API server address is not hardcoded. It is passed in at build/run time
via `--dart-define`. If omitted, it defaults to `http://localhost:8080/restaurant_api/`
(useful for local development against a server running on the same machine).

```bash
# Local development (default, no flag needed)
flutter run

# Development server on the LAN
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8080/restaurant_api/

# Staging
flutter build apk --dart-define=API_BASE_URL=https://staging.example.com/restaurant_api/

# Production
flutter build apk --dart-define=API_BASE_URL=https://api.example.com/restaurant_api/
```

To change the server address for a device already built, rebuild with a
different `API_BASE_URL` value - no source code changes are needed.

### Building for this deployment (multiprosoftware.in)

This app is deployed against the live server at `multiprosoftware.in`, with
the PHP API under the `rsm/` folder and the web build served from the
`multiprorms/` folder. Use these exact commands - **the web build needs the
`--base-href` flag or it loads a blank page**, because the app is served
from a subfolder (`/multiprorms/`), not the domain root, and without
`--base-href` the built `index.html` requests its JS/asset files from the
wrong path and silently fails to load.

```bash
# Windows desktop
flutter build windows --dart-define=API_BASE_URL=http://www.multiprosoftware.in/rsm/

# Web (base-href MUST match the folder the build is deployed into on the server)
flutter build web --dart-define=API_BASE_URL=http://www.multiprosoftware.in/rsm/ --base-href=/multiprorms/

# Android APK
flutter build apk --dart-define=API_BASE_URL=http://www.multiprosoftware.in/rsm/
```

After `flutter build web`, upload the **entire contents** of `build/web/`
to the `multiprorms/` folder on the server, replacing everything - a partial
upload (e.g. only changed files) can leave stale JS/asset files that don't
match the new `index.html` and also produces a blank page.

If you're running this in Git Bash on Windows and a `/`-prefixed argument
(like `--base-href=/multiprorms/`) gets silently mangled into a Windows path
(e.g. `C:/Program Files/Git/multiprorms/`), prefix the command with
`MSYS_NO_PATHCONV=1` to disable that path conversion:

```bash
MSYS_NO_PATHCONV=1 flutter build web --dart-define=API_BASE_URL=http://www.multiprosoftware.in/rsm/ --base-href=/multiprorms/
```

### PHP server — database and server settings

Database credentials and the server's own `BASE_URL` live in
`restaurant_api/config.local.php`, which is **not committed** to version
control (see `.gitignore`).

Setup (one-time, per environment):

1. Copy `restaurant_api/config.example.php` to `restaurant_api/config.local.php`.
2. Edit `config.local.php` and fill in your database host/username/password/
   name and the server's `BASE_URL`.

`restaurant_api/db.php` and any script needing `BASE_URL` read these values
from `config.local.php` automatically - no code changes are needed to point
the API at a different database or server address.
