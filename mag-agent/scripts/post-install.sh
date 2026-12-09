#!/bin/bash
# Post-install hook of MAG Agent. install.sh runs every executable in
# <KISS_HOME>/post-install.d/ after each install or update of the app,
# with KISS_HOME (the state directory, ~/.mag) and KISS_APP_DIR (the
# installed app, ~/.mag/mag) set. It copies the brand overlay of this
# repository over the installed webapp media again, so an update of KISS
# never brings the stock KISS Sorcar name and logos back. It also puts
# the daemon launcher home-template/start-mag-web.py into ~/.mag: kiss-web
# has no port argument, the app is installed byte-compiled (there is no
# web_server.py to patch), so the launcher wraps RemoteAccessServer and
# runs kiss-web's own main() on MAG_WEB_PORT (default 8788).
#
# The hook is a one-line ``exec <script>`` stub written by
# scripts/install.sh of this repository, which points it at the copy of
# this file inside the git checkout (install.sh updates that checkout
# from its upstream before the hook runs).
set -eu

BRAND_DIR="$(cd "$(dirname "$0")/../.brand" && pwd)"
MEDIA_DIR="$KISS_APP_DIR/src/kiss/webapp/media"

for f in brand.json brand.css kiss-icon.svg kiss-icon.png welcome-logo.png welcome-logo-dark.png; do
    if [ -f "$BRAND_DIR/$f" ]; then
        cp -f "$BRAND_DIR/$f" "$MEDIA_DIR/$f"
        echo "      MAG Agent brand: $f"
    fi
done

LAUNCHER="$KISS_APP_DIR/../start-mag-web.py"
cp -f "$(dirname "$0")/../home-template/start-mag-web.py" "$LAUNCHER"
echo "      MAG Agent launcher: $LAUNCHER (port ${MAG_WEB_PORT:-8788})"
