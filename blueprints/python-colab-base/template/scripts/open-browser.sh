#!/usr/bin/env bash
# Detect installed browsers (Safari, Chrome, Firefox, Edge) across macOS, Linux,
# and Windows (Git Bash / MSYS2 / Cygwin), prompt the user to select one, and
# open the given URL in that browser.

set -euo pipefail

if [ "$#" -ne 1 ] || [ -z "$1" ]; then
    printf "\033[0;31m✗ Usage: %s <url>\033[0m\n" "$0" >&2
    exit 1
fi

URL="$1"
OS_NAME="${BROWSER_DETECT_OS:-$(uname -s)}"

BROWSER_LABELS=()
BROWSER_KINDS=()
BROWSER_TARGETS=()

add_browser() {
    BROWSER_LABELS+=("$1")
    BROWSER_KINDS+=("$2")
    BROWSER_TARGETS+=("$3")
}

detect_macos_browsers() {
    if [ -d "/Applications/Safari.app" ] || [ -d "/System/Volumes/Preboot/Cryptexes/App/System/Applications/Safari.app" ]; then
        add_browser "Safari" "macos" "Safari"
    fi
    if [ -d "/Applications/Google Chrome.app" ] || [ -d "$HOME/Applications/Google Chrome.app" ]; then
        add_browser "Chrome" "macos" "Google Chrome"
    fi
    if [ -d "/Applications/Firefox.app" ] || [ -d "$HOME/Applications/Firefox.app" ]; then
        add_browser "Firefox" "macos" "Firefox"
    fi
    if [ -d "/Applications/Microsoft Edge.app" ] || [ -d "$HOME/Applications/Microsoft Edge.app" ]; then
        add_browser "Edge" "macos" "Microsoft Edge"
    fi
}

first_command() {
    local candidate
    for candidate in "$@"; do
        if command -v "$candidate" >/dev/null 2>&1; then
            command -v "$candidate"
            return 0
        fi
    done
    return 1
}

first_executable() {
    local candidate
    for candidate in "$@"; do
        if [ -n "$candidate" ] && [ -x "$candidate" ]; then
            printf "%s\n" "$candidate"
            return 0
        fi
    done
    return 1
}

detect_linux_browsers() {
    local bin
    if bin="$(first_command google-chrome google-chrome-stable chromium chromium-browser)"; then
        add_browser "Chrome" "exec" "$bin"
    fi
    if bin="$(first_command firefox)"; then
        add_browser "Firefox" "exec" "$bin"
    fi
    if bin="$(first_command microsoft-edge microsoft-edge-stable)"; then
        add_browser "Edge" "exec" "$bin"
    fi
}

detect_windows_browsers() {
    local bin local_app_data
    local_app_data="${LOCALAPPDATA:-}"

    if bin="$(first_command chrome chrome.exe)" || bin="$(first_executable \
        "/c/Program Files/Google/Chrome/Application/chrome.exe" \
        "/c/Program Files (x86)/Google/Chrome/Application/chrome.exe" \
        "${local_app_data:+$local_app_data/Google/Chrome/Application/chrome.exe}")"; then
        add_browser "Chrome" "exec" "$bin"
    fi
    if bin="$(first_command firefox firefox.exe)" || bin="$(first_executable \
        "/c/Program Files/Mozilla Firefox/firefox.exe" \
        "/c/Program Files (x86)/Mozilla Firefox/firefox.exe")"; then
        add_browser "Firefox" "exec" "$bin"
    fi
    if bin="$(first_command msedge msedge.exe)" || bin="$(first_executable \
        "/c/Program Files (x86)/Microsoft/Edge/Application/msedge.exe" \
        "/c/Program Files/Microsoft/Edge/Application/msedge.exe")"; then
        add_browser "Edge" "exec" "$bin"
    fi
}

case "$OS_NAME" in
    Darwin)
        detect_macos_browsers
        ;;
    Linux)
        detect_linux_browsers
        ;;
    MINGW*|MSYS*|CYGWIN*)
        detect_windows_browsers
        ;;
    *)
        printf "\033[0;31m✗ Unsupported operating system: %s\033[0m\n" "$OS_NAME" >&2
        exit 1
        ;;
esac

BROWSER_COUNT="${#BROWSER_LABELS[@]}"
if [ "$BROWSER_COUNT" -eq 0 ]; then
    printf "\033[0;31m✗ No supported browser found (checked: Safari, Chrome, Firefox, Edge)\033[0m\n" >&2
    printf "  Open manually: %s\n" "$URL" >&2
    exit 1
fi

printf "\033[0;34mSelect a browser to open:\033[0m %s\n" "$URL"
idx=1
for label in "${BROWSER_LABELS[@]}"; do
    printf "  %d) %s\n" "$idx" "$label"
    idx=$((idx + 1))
done

printf "Enter choice [1-%d]: " "$BROWSER_COUNT"
if ! IFS= read -r choice; then
    printf "\033[0;31m✗ No browser selection provided\033[0m\n" >&2
    exit 1
fi

case "$choice" in
    ''|*[!0-9]*)
        printf "\033[0;31m✗ Invalid selection: %s (expected 1-%d)\033[0m\n" "$choice" "$BROWSER_COUNT" >&2
        exit 1
        ;;
esac

if [ "$choice" -lt 1 ] || [ "$choice" -gt "$BROWSER_COUNT" ]; then
    printf "\033[0;31m✗ Selection out of range: %s (expected 1-%d)\033[0m\n" "$choice" "$BROWSER_COUNT" >&2
    exit 1
fi

selected_index=$((choice - 1))
selected_label="${BROWSER_LABELS[$selected_index]}"
selected_kind="${BROWSER_KINDS[$selected_index]}"
selected_target="${BROWSER_TARGETS[$selected_index]}"

printf "Opening in %s...\n" "$selected_label"
if [ "$selected_kind" = "macos" ]; then
    open -a "$selected_target" "$URL"
else
    nohup "$selected_target" "$URL" </dev/null >/dev/null 2>&1 &
fi
printf "\033[0;32m✓ Opened in %s\033[0m\n" "$selected_label"
