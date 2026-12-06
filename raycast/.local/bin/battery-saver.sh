#!/bin/bash

# @raycast.schemaVersion 1
# @raycast.title Battery Saver
# @raycast.mode fullOutput
# @raycast.packageName Mac Workflow
# @raycast.icon 🔋
# @raycast.description Stop or pause unnecessary background processes to extend macOS battery life

set -u

export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin:${PATH:-}"

TARGET_USER="${SUDO_USER:-$USER}"
TARGET_UID="$(id -u "$TARGET_USER")"
IS_ROOT=0
[ "$(id -u)" -eq 0 ] && IS_ROOT=1

ACTION="on"
INCLUDE_ROOT=0
INCLUDE_DEV=0
DISABLE_BT=0

usage() {
    cat <<'EOF'
Usage: battery-saver [on|off|status] [options]

Commands:
  on       Stop/pause unnecessary background processes for battery mode (default)
  off      Resume paused daemons and restore stopped user helpers/services
  status   Show what battery-draining background processes are currently active

Options:
  --root   Also manage root LaunchDaemons, Spotlight indexing, and pmset (requires sudo)
  --dev    Also stop lingering agy, java, and LSP server processes on `on`
  --bt     Also turn Bluetooth off on `on` (or on on `off`) via blueutil
  -h, --help
EOF
}

for arg in "$@"; do
    case "$arg" in
        on|off|status) ACTION="$arg" ;;
        --root) INCLUDE_ROOT=1 ;;
        --dev) INCLUDE_DEV=1 ;;
        --bt) DISABLE_BT=1 ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            echo "Unknown option: $arg" >&2
            usage >&2
            exit 1
            ;;
    esac
done

# Automatically enable --root tasks when the user invokes the script with sudo
if [ "$IS_ROOT" -eq 1 ]; then
    INCLUDE_ROOT=1
fi

run_as_user() {
    if [ "$IS_ROOT" -eq 1 ] && [ -n "${SUDO_USER:-}" ]; then
        launchctl asuser "$TARGET_UID" sudo -u "$TARGET_USER" "$@"
    else
        "$@"
    fi
}

quit_gui_helper() {
    local app_name="$1"
    local bundle_id="$2"
    local proc_pattern="$3"

    if pgrep -u "$TARGET_USER" -f "$proc_pattern" >/dev/null 2>&1; then
        run_as_user osascript -e "tell application id \"$bundle_id\" to quit" >/dev/null 2>&1 || true
        sleep 0.5
        if pgrep -u "$TARGET_USER" -f "$proc_pattern" >/dev/null 2>&1; then
            pkill -TERM -u "$TARGET_USER" -f "$proc_pattern" 2>/dev/null || true
            sleep 0.3
            pkill -KILL -u "$TARGET_USER" -f "$proc_pattern" 2>/dev/null || true
        fi
        echo "  [stopped] $app_name"
    fi
}

signal_user_procs() {
    local sig="$1"
    local label="$2"
    shift 2
    local pids
    pids="$(pgrep -u "$TARGET_USER" -f "/$1([[:space:]]|$)" 2>/dev/null || true)"
    [ -z "$pids" ] && return 0

    if kill "-$sig" $pids 2>/dev/null; then
        echo "  [$label] $1 (PID(s): $(echo "$pids" | tr '\n' ' ' | sed 's/ *$//'))"
    else
        echo "  [protected/skipped] $1 (SIP or permission denied for SIG$sig)"
    fi
}

stop_user_launchd_if_loaded() {
    local label="$1"
    local display="$2"
    if run_as_user launchctl print "gui/$TARGET_UID/$label" >/dev/null 2>&1; then
        if run_as_user launchctl bootout "gui/$TARGET_UID/$label" >/dev/null 2>&1; then
            echo "  [unloaded] $display ($label)"
        fi
    fi
}

find_lingering_dev_pids() {
    ps -u "$TARGET_USER" -o pid=,ppid=,args= | /usr/bin/awk -v self="$$" -v parent="$PPID" '
    {
        pid = $1
        ppid = $2
        if (pid == self || pid == parent) next

        cmd = $0
        sub(/^[[:space:]]*[0-9]+[[:space:]]+[0-9]+[[:space:]]+/, "", cmd)

        if (cmd ~ /(^|\/)awk[[:space:]]+-v[[:space:]]+self=/ || cmd ~ /battery-saver/) next
        if (cmd ~ /^(\/System\/|\/usr\/libexec\/|\/usr\/sbin\/|\/Applications\/Raycast\.app\/)/) next

        if (cmd ~ /(^|[[:space:]\/])(agy|java|jdtls|clangd|rust-analyzer|gopls|pyright|pyright-langserver|basedpyright-langserver|pylsp|ruff-lsp|marksman|emmet-ls|eslint_d|zls|taplo|tinymist|texlab|nil|nixd|solargraph|ruby-lsp|sourcekit-lsp|lua-language-server|vscode-(css|html|json|eslint|markdown)-language-server|[A-Za-z0-9._-]+-(language-server|languageserver|langserver))([[:space:]]|$)/ ||
            cmd ~ /\/Applications\/Antigravity\.app\// ||
            cmd ~ /\/\.gemini\/(bin\/agy|antigravity\/)/ ||
            cmd ~ /language_server_/ ||
            cmd ~ /\/mason\/packages\/(deno\/deno[[:space:]]+lsp|[^[:space:]]*lsp|[^[:space:]]*language-server)/ ||
            cmd ~ /(^|[[:space:]\/])(deno[[:space:]]+lsp|ruff[[:space:]]+server)([[:space:]]|$)/) {
            print pid
        }
    }'
}

cmd_status() {
    echo "=== Power Profile (Battery) ==="
    pmset -g custom | awk '
        /^Battery Power:/ { in_bat=1; print; next }
        /^AC Power:/ { in_bat=0 }
        in_bat && /(lowpowermode|powernap|tcpkeepalive|ttyskeepawake|displaysleep|sleep )/ { print }
    '

    if command -v blueutil >/dev/null 2>&1; then
        echo "  Bluetooth power: $(blueutil --power 2>/dev/null || echo unknown)"
    fi

    echo
    echo "=== User Background Processes ==="
    local targets=(
        "Stats:/Applications/Stats.app/Contents/MacOS/Stats"
        "WidgetsExtension:/Applications/Stats.app/Contents/PlugIns/WidgetsExtension.appex"
        "adb:(^|/)adb( |$)"
        "ollama:(^|/)ollama( |$)"
        "Mac Mouse Fix Helper:Mac Mouse Fix Helper"
        "Free Download Manager:org\.freedownloadmanager|Free Download Manager"
        "mediaanalysisd:/mediaanalysisd$"
        "photoanalysisd:/photoanalysisd$"
        "cloudphotod:(^|/)cloudphotod$"
        "StocksWidget:StocksWidget\.appex"
    )
    local item name pat pids state
    for item in "${targets[@]}"; do
        name="${item%%:*}"
        pat="${item#*:}"
        pids="$(pgrep -u "$TARGET_USER" -f "$pat" 2>/dev/null | tr '\n' ' ' | sed 's/ *$//' || true)"
        if [ -n "$pids" ]; then
            state="$(ps -o state= -p "${pids%% *}" 2>/dev/null | tr -d ' ' || true)"
            echo "  [running state=$state] $name (PID(s): $pids)"
        else
            echo "  [stopped] $name"
        fi
    done

    local dev_pids
    dev_pids="$(find_lingering_dev_pids | tr '\n' ' ' | sed 's/ *$//' || true)"
    if [ -n "$dev_pids" ]; then
        echo "  [running] agy/java/LSP PID(s): $dev_pids"
    else
        echo "  [none] agy/java/LSP processes"
    fi

    echo
    echo "=== Root Daemons & Spotlight (need --root / sudo to manage) ==="
    for pat_label in \
        "tailscaled:/tailscaled$" \
        "com.docker.vmnetd:com\.docker\.vmnetd" \
        "mds:/Support/mds$" \
        "mds_stores:/Support/mds_stores$" \
        "com.objective-see.lulu.extension (cannot kill safely; Launchd NetworkExtension):com\.objective-see\.lulu\.extension"
    do
        name="${pat_label%%:*}"
        pat="${pat_label#*:}"
        pids="$(pgrep -f "$pat" 2>/dev/null | tr '\n' ' ' | sed 's/ *$//' || true)"
        if [ -n "$pids" ]; then
            echo "  [running] $name (PID(s): $pids)"
        else
            echo "  [stopped] $name"
        fi
    done
}

cmd_on() {
    echo "Enabling battery saver mode..."

    # 1. Menu bar hardware monitor (constant SMC/sensor polling)
    quit_gui_helper "Stats" "eu.exelban.Stats" "/Applications/Stats.app/Contents/MacOS/Stats"
    if pgrep -u "$TARGET_USER" -f "/Applications/Stats.app/Contents/PlugIns/WidgetsExtension" >/dev/null 2>&1; then
        pkill -TERM -u "$TARGET_USER" -f "/Applications/Stats.app/Contents/PlugIns/WidgetsExtension" 2>/dev/null || true
        echo "  [stopped] Stats WidgetsExtension"
    fi

    # 2. Android Debug Bridge server
    if pgrep -u "$TARGET_USER" -x "adb" >/dev/null 2>&1; then
        run_as_user adb kill-server >/dev/null 2>&1 || true
        pkill -TERM -u "$TARGET_USER" -x "adb" 2>/dev/null || true
        echo "  [stopped] adb server"
    fi

    # 3. Ollama local LLM daemon
    stop_user_launchd_if_loaded "com.ollama.ollama" "Ollama"
    if pgrep -u "$TARGET_USER" -x "ollama" >/dev/null 2>&1; then
        pkill -TERM -u "$TARGET_USER" -x "ollama" 2>/dev/null || true
        echo "  [stopped] ollama"
    fi

    # 4. Third-party background helpers that aren't essential on battery
    stop_user_launchd_if_loaded "org.freedownloadmanager.fdm6" "Free Download Manager"
    signal_user_procs STOP "paused" "Mac Mouse Fix Helper"

    # 5. Pause heavy macOS background analysis/sync/widget daemons without triggering launchd respawn
    for proc in mediaanalysisd mediaanalysisd-access photoanalysisd cloudphotod StocksWidget; do
        signal_user_procs STOP "paused" "$proc"
    done

    # 6. Optional: kill lingering agy, java, and LSPs
    if [ "$INCLUDE_DEV" -eq 1 ]; then
        local dev_pids
        dev_pids="$(find_lingering_dev_pids || true)"
        if [ -n "$dev_pids" ]; then
            echo "$dev_pids" | xargs kill -TERM 2>/dev/null || true
            sleep 0.5
            dev_pids="$(find_lingering_dev_pids || true)"
            if [ -n "$dev_pids" ]; then
                echo "$dev_pids" | xargs kill -KILL 2>/dev/null || true
            fi
            echo "  [stopped] agy/java/LSP processes"
        fi
    fi

    # 7. Optional: disable Bluetooth
    if [ "$DISABLE_BT" -eq 1 ] && command -v blueutil >/dev/null 2>&1; then
        run_as_user blueutil --power 0 >/dev/null 2>&1 || true
        echo "  [disabled] Bluetooth"
    fi

    # 8. Root-level battery optimizations (only with sudo / --root)
    if [ "$INCLUDE_ROOT" -eq 1 ]; then
        if [ "$IS_ROOT" -ne 1 ]; then
            echo "  [skipped] --root options require sudo (run: sudo $0 on --root)"
        else
            for label in \
                homebrew.mxcl.tailscale \
                com.docker.vmnetd \
                com.github.containers.podman.helper-milinda \
                com.microsoft.autoupdate.helper \
                com.microsoft.office.licensingV2.helper
            do
                if launchctl print "system/$label" >/dev/null 2>&1; then
                    launchctl bootout "system/$label" >/dev/null 2>&1 && echo "  [unloaded] system/$label" || true
                fi
            done

            mdutil -a -i off >/dev/null 2>&1 && echo "  [disabled] Spotlight indexing (mds/mds_stores)" || true
            pmset -b lowpowermode 1 powernap 0 tcpkeepalive 0 ttyskeepawake 0 >/dev/null 2>&1 \
                && echo "  [applied] pmset battery profile (ttyskeepawake=0)" || true
        fi
    else
        echo "  [tip] Run with 'sudo $0 on --root' to also stop tailscaled/docker, pause Spotlight, and set ttyskeepawake=0."
    fi

    echo "Battery saver mode active."
}

cmd_off() {
    echo "Restoring paused/stopped background services..."

    for proc in "Mac Mouse Fix Helper" mediaanalysisd mediaanalysisd-access photoanalysisd cloudphotod StocksWidget; do
        signal_user_procs CONT "resumed" "$proc"
    done

    if [ -d "/Applications/Stats.app" ]; then
        run_as_user open -g -a "Stats" >/dev/null 2>&1 || true
        echo "  [started] Stats"
    fi

    if [ "$DISABLE_BT" -eq 1 ] && command -v blueutil >/dev/null 2>&1; then
        run_as_user blueutil --power 1 >/dev/null 2>&1 || true
        echo "  [enabled] Bluetooth"
    fi

    if [ "$INCLUDE_ROOT" -eq 1 ]; then
        if [ "$IS_ROOT" -ne 1 ]; then
            echo "  [skipped] --root restore requires sudo (run: sudo $0 off --root)"
        else
            for plist in \
                /Library/LaunchDaemons/homebrew.mxcl.tailscale.plist \
                /Library/LaunchDaemons/com.docker.vmnetd.plist
            do
                if [ -f "$plist" ]; then
                    launchctl bootstrap system "$plist" >/dev/null 2>&1 && echo "  [loaded] $(basename "$plist" .plist)" || true
                fi
            done

            mdutil -a -i on >/dev/null 2>&1 && echo "  [enabled] Spotlight indexing" || true
            pmset -b ttyskeepawake 1 >/dev/null 2>&1 && echo "  [restored] pmset ttyskeepawake=1" || true
        fi
    fi

    echo "Background services restored."
}

case "$ACTION" in
    status) cmd_status ;;
    on) cmd_on ;;
    off) cmd_off ;;
esac
