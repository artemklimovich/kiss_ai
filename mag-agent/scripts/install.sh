#!/bin/bash
# Installer of MAG Agent: KISS Sorcar with the MAG brand, installed into
# its own state directory ~/.mag next to the stock ~/.kiss.
#
#   scripts/install.sh            first install or update
#   MAG_HOME_ONLY=1 scripts/install.sh   only refresh the home files
#
# What it does:
#   1. Clones/updates the KISS checkout (KISS_URL, default the public
#      repository) into ~/.mag/kiss_ai.
#   2. Copies the brand overlay (.brand/*) into <checkout>/.brand/ so
#      install.sh of KISS applies it (it reads .brand/brand.json from
#      the checkout root and copies the files over the installed media).
#   3. Copies the home template (AGENTS.md, skills/, MY_MODELS.json,
#      mcp.json.template) into ~/.mag. Files already there are kept:
#      the installer never overwrites mcp.json, MY_MODELS.json,
#      AGENTS.md or a skill that is already present.
#   4. Writes the post-install hook ~/.mag/post-install.d/10-mag-brand
#      that reapplies the brand and the daemon launcher after every
#      later KISS update.
#   5. Runs KISS install.sh. It reads home_dir ".mag" from the overlay's
#      brand.json and builds the app in ~/.mag/mag.
#
# The kiss-web daemon of ~/.mag listens on the same port as the stock one
# (8787) by default, and kiss-web has no port argument (the app is even
# installed byte-compiled). So the post-install hook puts the launcher
# home-template/start-mag-web.py into ~/.mag: it wraps RemoteAccessServer
# and runs kiss-web's own main() on MAG_WEB_PORT (default 8788).
#
#   bash scripts/install.sh
#
# On Windows the install.sh of KISS also rewrites the shared launchers in
# ~/.local/bin (sorcar, sorcar.cmd, rsorcar, sorcar-docker) so they point
# at ~/.mag/mag. When ~/.kiss exists this script saves them first and
# puts them back afterwards, so the stock KISS keeps its own commands;
# the MAG Agent daemon is then started from its own directory:
#
#   KISS_HOME=~/.mag ~/.mag/mag/.venv/Scripts/python ~/.mag/start-mag-web.py
#
# The same command starts it again after a reboot: the Windows logon
# autostart (kiss/server/windows_install.py) belongs to the stock
# ~/.kiss and is left to it.
#
# Before the run fill in the keys outside the git repository: copy
# home-template/MY_MODELS.json to MY_MODELS.local.json and
# home-template/mcp.json.template to mcp.local.json, and put the
# RouterAI key, the path to the magmaster checkout and the personal
# MAG Master API key there (*.local.json is git-ignored).

set -eu

REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
TEMPLATE_DIR="$REPO_DIR/home-template"
KISS_HOME_DIR="${KISS_HOME:-$HOME/.mag}"
KISS_URL="${KISS_URL:-https://github.com/ksenxx/kiss_ai.git}"
KISS_CHECKOUT="${KISS_CHECKOUT:-$KISS_HOME_DIR/kiss_ai}"
PORT="${MAG_WEB_PORT:-8788}"

echo "Installing MAG Agent"
echo "   state directory: $KISS_HOME_DIR"
echo "   KISS checkout:   $KISS_CHECKOUT"
echo "   web port:        $PORT"

if [ -d "$KISS_CHECKOUT/.git" ]; then
    echo "   Updating KISS checkout..."
    git -C "$KISS_CHECKOUT" pull --ff-only
else
    echo "   Cloning KISS into $KISS_CHECKOUT..."
    git clone --depth 1 "$KISS_URL" "$KISS_CHECKOUT"
fi

echo "   Copying the brand overlay into the checkout..."
mkdir -p "$KISS_CHECKOUT/.brand"
cp -f "$REPO_DIR/.brand/"* "$KISS_CHECKOUT/.brand/"

echo "   Copying the home template into $KISS_HOME_DIR (existing files are kept)..."
mkdir -p "$KISS_HOME_DIR/skills" "$KISS_HOME_DIR/post-install.d"
# The keys never enter the git repository: home-template/ carries the
# templates with placeholders, and the filled-in copies sit beside
# them as *.local.json (git-ignored). A *.local.json wins over its
# template.
for f in AGENTS.md MY_INJECTION.md MY_MODELS.json mcp.json; do
    src="$TEMPLATE_DIR/$f"
    [ -f "$TEMPLATE_DIR/$f.template" ] && src="$TEMPLATE_DIR/$f.template"
    [ -f "$TEMPLATE_DIR/${f%.*}.local.json" ] && src="$TEMPLATE_DIR/${f%.*}.local.json"
    if [ ! -f "$KISS_HOME_DIR/$f" ] && [ -f "$src" ]; then
        cp "$src" "$KISS_HOME_DIR/$f"
        echo "      $f"
    fi
done
for d in "$TEMPLATE_DIR"/skills/*/; do
    name="$(basename "$d")"
    if [ ! -e "$KISS_HOME_DIR/skills/$name" ]; then
        cp -r "$d" "$KISS_HOME_DIR/skills/$name"
        echo "      skills/$name"
    fi
done

# The hook must be a one-line ``exec <script>`` stub for install.sh to
# find the checkout it updates (hook_checkout_dir there): it greps the
# first line starting with ``exec`` and shell-evaluates the rest, so the
# path is written double-quoted ($REPO_DIR may hold spaces and
# non-ASCII letters, which printf %q would turn into $'...' bytes that
# eval mangles). Git Bash on NTFS grants the exec bit to a file that has
# a shebang, hence the first line.
hook="$KISS_HOME_DIR/post-install.d/10-mag-brand"
{ echo '#!/bin/bash'; echo "exec \"$REPO_DIR/scripts/post-install.sh\""; } > "$hook"
chmod +x "$hook"
echo "   Post-install hook: $hook"

if [ "${MAG_HOME_ONLY:-0}" = "1" ]; then
    echo "MAG_HOME_ONLY=1: the home files are in place, KISS install.sh not run."
    exit 0
fi

echo "   Running KISS install.sh..."

# The KISS installer rewrites the launchers in ~/.local/bin so they run
# the app it installs. Next to a stock ~/.kiss they must keep running
# that one: save them and put them back below.
SAVED_LAUNCHERS=""
if [ -d "$HOME/.kiss" ]; then
    SAVED_LAUNCHERS="$(mktemp -d)"
    for name in sorcar sorcar.cmd rsorcar sorcar-docker; do
        [ -f "$HOME/.local/bin/$name" ] && cp -p "$HOME/.local/bin/$name" "$SAVED_LAUNCHERS/"
    done
fi

# KISS_SKIP_LAUNCH: the installer must not look for a daemon on its own
# port (8787, where the stock kiss-web runs) nor restart or register one.
# The daemon of ~/.mag is started by hand through ~/.mag/start-mag-web.py.
KISS_HOME="$KISS_HOME_DIR" KISS_WEB_PORT=8787 KISS_SKIP_LAUNCH=1 \
    bash "$KISS_CHECKOUT/install.sh" --non-interactive

if [ -n "$SAVED_LAUNCHERS" ]; then
    for name in sorcar sorcar.cmd rsorcar sorcar-docker; do
        [ -f "$SAVED_LAUNCHERS/$name" ] && cp -p "$SAVED_LAUNCHERS/$name" "$HOME/.local/bin/$name"
    done
    rm -rf "$SAVED_LAUNCHERS"
    echo "   Kept the ~/.local/bin launchers of ~/.kiss"
fi
