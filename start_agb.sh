#!/bin/bash
# Auto Game Builder macOS Launcher
#
# Started by hand: does nothing when AGB already answers.
# Started by launchd: never gives up while another copy answers. After
# `launchctl kickstart -k` the old server can still answer for a few seconds;
# ending here would leave no server at all once it is gone, because launchd does
# not start a job again that ended without an error. So wait for it to go, and
# after half a minute replace it when it was left behind.

DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$DIR" || exit 1

PYTHON="${AGB_PYTHON:-$DIR/.venv/bin/python}"
PORT="${AGB_PORT:-$(cd server && "$PYTHON" -c 'from config.settings_loader import get_settings; print(int(get_settings().get("port", 8000)))' 2>/dev/null)}"
PORT="${PORT:-8000}"
WAIT_SECONDS="${AGB_WAIT_SECONDS:-30}"

answers() {
    curl -s -o /dev/null --max-time 5 "http://127.0.0.1:$PORT/api/health"
}

listener() {
    lsof -nP -t -iTCP:"$PORT" -sTCP:LISTEN 2>/dev/null | head -1
}

parent_of() {
    ps -o ppid= -p "$1" 2>/dev/null | tr -d ' '
}

# True for a server left behind by an earlier service run: launchd runs one copy
# of us, so a server (or its watchdog, server/main.py) that hangs directly under
# launchd and is not ours has nobody looking after it. One started in a terminal
# hangs under that terminal's shell and is left alone.
orphaned() {
    local parent
    parent="$(parent_of "$(listener)")"
    [ -n "$parent" ] && { [ "$parent" = "1" ] || [ "$(parent_of "$parent")" = "1" ]; }
}

# The old watchdog goes first, or it would start its server again. main.py then
# clears the port.
end_orphan() {
    local parent
    parent="$(parent_of "$(listener)")"
    if [ -n "$parent" ] && [ "$parent" != "1" ]; then
        kill -TERM "$parent"
        for _ in 1 2 3 4 5 6 7 8 9 10; do
            kill -0 "$parent" 2>/dev/null || break
            sleep 1
        done
    fi
}

by_launchd() {
    [ -n "$XPC_SERVICE_NAME" ] && [ "$XPC_SERVICE_NAME" != "0" ] && [ "$PPID" = "1" ]
}

if answers; then
    if ! by_launchd && [ -z "$AGB_WAIT" ]; then
        echo "AGB is already running at http://127.0.0.1:$PORT"
        exit 0
    fi
    echo "$(date '+%Y-%m-%d %H:%M:%S') Another AGB server still answers on port $PORT; waiting for it to end"
    waited=0
    while answers; do
        if [ "$waited" -ge "$WAIT_SECONDS" ] && orphaned; then
            echo "$(date '+%Y-%m-%d %H:%M:%S') That server was left behind by an earlier run; replacing it"
            end_orphan
            break
        fi
        sleep 2
        waited=$((waited + 2))
    done
fi

echo "=========================================="
echo " Starting Auto Game Builder (macOS)       "
echo "=========================================="

# Builds find this environment's python3 through PATH.
[ -f "$DIR/.venv/bin/activate" ] && source "$DIR/.venv/bin/activate"

# exec: launchd's stop signal then reaches main.py, which ends its children.
exec "$PYTHON" "$DIR/server/main.py"
