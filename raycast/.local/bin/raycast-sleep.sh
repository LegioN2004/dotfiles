#!/bin/bash

# @raycast.schemaVersion 1
# @raycast.title Sleep down
# @raycast.mode compact
# @raycast.packageName Mac Workflow
# @raycast.description Quit all apps except Finder, disable Bluetooth and sleep

set -e

echo "Preparing Mac for sleep..."

# Gracefully detach all connected tmux clients so terminals close cleanly without prompt
if command -v tmux >/dev/null 2>&1; then
    tmux detach-client -a 2>/dev/null || true
fi

# Gracefully quit all running GUI applications except Finder and Raycast.
osascript <<'APPLESCRIPT'
set excludedNames to {"Finder", "Raycast"}
set excludedBundles to {"com.apple.finder", "com.raycast.macos"}

-- Step 1: Gather list of apps to quit upfront (avoids invalid IPC connection errors when apps terminate)
set appsToQuit to {}
tell application "System Events"
    set procList to every application process whose background only is false
    repeat with p in procList
        set pName to ""
        set bId to ""
        try
            set pName to name of p
        end try
        try
            set bId to bundle identifier of p
        end try

        if (pName is not in excludedNames) and (bId is not in excludedBundles) then
            set end of appsToQuit to {appName:pName, bundleId:bId}
        end if
    end repeat
end tell

-- Step 2: Request each target app to quit
repeat with appInfo in appsToQuit
    set bId to bundleId of appInfo
    set aName to appName of appInfo
    if bId is not "" then
        try
            tell application id bId to quit
        end try
    else if aName is not "" then
        try
            tell application aName to quit
        end try
    end if
end repeat

-- Step 3: Wait up to 5 seconds for apps to exit cleanly without raising errors
repeat with attempt from 1 to 10
    set stillRunning to false
    tell application "System Events"
        set currentProcs to every application process whose background only is false
        repeat with p in currentProcs
            set pName to ""
            try
                set pName to name of p
            end try
            if (pName is not "") and (pName is not in excludedNames) then
                set stillRunning to true
                exit repeat
            end if
        end repeat
    end tell
    if not stillRunning then
        exit repeat
    end if
    delay 0.5
end repeat
APPLESCRIPT

echo "Applications closed."

# Quit LuLu firewall menu bar app (LSUIElement=1 apps are skipped by System Events' background-only filter)
if pgrep -x "LuLu" >/dev/null 2>&1; then
    echo "Quitting LuLu..."
    osascript -e 'tell application id "com.objective-see.lulu.app" to quit' >/dev/null 2>&1 || true
    for _ in {1..10}; do
        pgrep -x "LuLu" >/dev/null 2>&1 || break
        sleep 0.2
    done
    if pgrep -x "LuLu" >/dev/null 2>&1; then
        pkill -TERM -x "LuLu" 2>/dev/null || true
        sleep 0.5
        pkill -KILL -x "LuLu" 2>/dev/null || true
    fi
fi

# Quit Handy dictation app (menu-bar/accessory apps or worker children can be skipped by System Events)
if pgrep -f "/Applications/Handy.app/Contents/MacOS/handy" >/dev/null 2>&1; then
    echo "Quitting Handy..."
    osascript -e 'tell application id "com.pais.handy" to quit' >/dev/null 2>&1 || true
    for _ in {1..10}; do
        pgrep -f "/Applications/Handy.app/Contents/MacOS/handy" >/dev/null 2>&1 || break
        sleep 0.2
    done
    if pgrep -f "/Applications/Handy.app/Contents/MacOS/handy" >/dev/null 2>&1; then
        pkill -TERM -f "/Applications/Handy.app/Contents/MacOS/handy" 2>/dev/null || true
        sleep 0.5
        pkill -KILL -f "/Applications/Handy.app/Contents/MacOS/handy" 2>/dev/null || true
    fi
fi

# Note: com.objective-see.lulu.extension is a root-owned macOS Network System Extension
# managed by launchd; an unprivileged Raycast script cannot terminate it (and launchd
# respawns active SystemExtensions if killed), so only the user-space LuLu menu bar app is quit here.

# Kill any lingering Antigravity (`agy`), Java, or LSP processes (including node/python-wrapped LSPs)
find_lingering_dev_pids() {
    ps -u "$USER" -o pid=,ppid=,args= | /usr/bin/awk -v self="$$" -v parent="$PPID" '
    {
        pid = $1
        ppid = $2
        if (pid == self || pid == parent) next

        cmd = $0
        sub(/^[[:space:]]*[0-9]+[[:space:]]+[0-9]+[[:space:]]+/, "", cmd)

        # Skip this matcher/script, macOS system daemons, and Raycast itself
        if (cmd ~ /(^|\/)awk[[:space:]]+-v[[:space:]]+self=/ || cmd ~ /raycast-sleep\.sh/) next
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

lingering_pids="$(find_lingering_dev_pids || true)"
if [ -n "$lingering_pids" ]; then
    echo "Stopping lingering agy, java, and LSP processes..."
    echo "$lingering_pids" | xargs kill -TERM 2>/dev/null || true
    for _ in {1..10}; do
        lingering_pids="$(find_lingering_dev_pids || true)"
        [ -z "$lingering_pids" ] && break
        sleep 0.2
    done
    lingering_pids="$(find_lingering_dev_pids || true)"
    if [ -n "$lingering_pids" ]; then
        echo "$lingering_pids" | xargs kill -KILL 2>/dev/null || true
    fi
fi

# Disable Bluetooth
if command -v blueutil >/dev/null 2>&1; then
    blueutil --power 0
elif [ -x /opt/homebrew/bin/blueutil ]; then
    /opt/homebrew/bin/blueutil --power 0
elif [ -x /usr/local/bin/blueutil ]; then
    /usr/local/bin/blueutil --power 0
fi

echo "Bluetooth disabled."

# Brief pause before sleep
sleep 1

echo "Putting Mac to sleep..."
/usr/bin/pmset sleepnow
