#!/usr/bin/env bash
# Start local JupyterLab (with Jupytext) on notebooks/ with RUNTIME_PROFILE=local,
# wait for the tokenized local URL, and open it via scripts/open-browser.sh.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_FILE="$(mktemp)"
JUPYTER_PID=""

cleanup() {
    set +e
    if [ -n "$JUPYTER_PID" ] && kill -0 "$JUPYTER_PID" 2>/dev/null; then
        kill "$JUPYTER_PID" 2>/dev/null
        wait "$JUPYTER_PID" 2>/dev/null
    fi
    rm -f "$LOG_FILE"
}

trap cleanup EXIT INT TERM

printf "\033[0;34m=== Starting Local JupyterLab (RUNTIME_PROFILE=local) ===\033[0m\n"
RUNTIME_PROFILE=local uv run jupyter lab --no-browser --notebook-dir=notebooks >"$LOG_FILE" 2>&1 &
JUPYTER_PID="$!"

URL=""
attempts=0
while [ "$attempts" -lt 60 ]; do
    if ! kill -0 "$JUPYTER_PID" 2>/dev/null; then
        printf "\033[0;31m✗ JupyterLab exited unexpectedly:\033[0m\n" >&2
        cat "$LOG_FILE" >&2
        exit 1
    fi
    if grep -Eq 'https?://(localhost|127\.0\.0\.1):[0-9]+/lab\?token=[A-Za-z0-9]+' "$LOG_FILE"; then
        URL="$(grep -Eo 'https?://(localhost|127\.0\.0\.1):[0-9]+/lab\?token=[A-Za-z0-9]+' "$LOG_FILE" | head -n 1)"
        break
    fi
    sleep 0.5
    attempts=$((attempts + 1))
done

if [ -z "$URL" ]; then
    printf "\033[0;31m✗ Timed out waiting for JupyterLab URL:\033[0m\n" >&2
    cat "$LOG_FILE" >&2
    exit 1
fi

printf "\033[0;32m✓ JupyterLab ready at %s\033[0m\n" "$URL"
"$SCRIPT_DIR/open-browser.sh" "$URL"
printf "JupyterLab is running (press Ctrl-C to stop)...\n"
wait "$JUPYTER_PID"
