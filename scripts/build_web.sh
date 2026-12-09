#!/bin/bash
# Builds the web release and writes a fresh deploy_version.txt into the
# output - this is what web/index.html's pageshow check (see
# pwa_IOS_Deployment.md) compares against sessionStorage to detect a new
# deployment even when iOS resumes a frozen PWA page instead of actually
# reloading it. Always build web deploys through this script, not a bare
# `flutter build web`, so that marker is never stale.
set -e

cd "$(dirname "$0")/.."

# Without this, Git Bash's MSYS layer rewrites "/multiprorms/" into a local
# filesystem path (e.g. "C:/Program Files/Git/multiprorms/") before Flutter
# ever sees it, since it looks like a POSIX absolute path.
export MSYS_NO_PATHCONV=1

flutter build web \
  --dart-define=API_BASE_URL=http://www.multiprosoftware.in/rsm/ \
  --base-href /multiprorms/

date -u +"%Y-%m-%dT%H:%M:%SZ" > build/web/deploy_version.txt

echo "Wrote build/web/deploy_version.txt: $(cat build/web/deploy_version.txt)"
