#!/usr/bin/env bash

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
# shellcheck disable=SC2034
YELLOW='\033[1;33m'
NC='\033[0m'

LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TESTS_ROOT="$(cd "$LIB_DIR/.." && pwd)"
REPO_ROOT="$(cd "$TESTS_ROOT/.." && pwd)"

log_section() {
    local message="$1"
    printf "\n${BLUE}=== %s ===${NC}\n" "$message"
}

log_pass() {
    local message="$1"
    printf "${GREEN}✓ %s${NC}\n" "$message"
}

log_fail() {
    local message="$1"
    printf "${RED}✗ %s${NC}\n" "$message"
}

_verify_command_runs() {
    local cmd="$1"

    case "$cmd" in
        go) "$cmd" version </dev/null >/dev/null 2>&1 ;;
        java) "$cmd" -version </dev/null >/dev/null 2>&1 ;;
        bash | dash | ksh | zsh) "$cmd" -c 'exit 0' </dev/null >/dev/null 2>&1 ;;
        busybox) "$cmd" true </dev/null >/dev/null 2>&1 ;;
        codesign) "$cmd" -d /usr/bin/true </dev/null >/dev/null 2>&1 ;;
        lipo) "$cmd" -info /usr/bin/true </dev/null >/dev/null 2>&1 ;;
        cl) "$cmd" </dev/null >/dev/null 2>&1 ;;
        *)
            "$cmd" --version </dev/null >/dev/null 2>&1 \
                || "$cmd" -version </dev/null >/dev/null 2>&1 \
                || "$cmd" version </dev/null >/dev/null 2>&1
            ;;
    esac
}

require_command() {
    local cmd="$1"
    local install_hint="$2"

    if ! command -v "$cmd" >/dev/null 2>&1; then
        log_fail "$cmd is not installed"
        printf "  %s\n" "$install_hint"
        exit 1
    fi

    if ! _verify_command_runs "$cmd"; then
        log_fail "$cmd is installed at $(command -v "$cmd") but failed to execute"
        printf "  %s\n" "$install_hint"
        exit 1
    fi

    log_pass "$cmd is installed"
    return 0
}

generate_project() {
    local temp_dir="$1"
    local template_path="$REPO_ROOT/blueprints/$TEMPLATE_DIR"
    local target_dir="$temp_dir/$PROJECT_NAME"
    local copier_args=()
    local entry

    for entry in "${COPIER_DATA[@]}"; do
        copier_args+=(--data "$entry")
    done

    if ! copier copy --trust --defaults \
        "${copier_args[@]}" \
        "$template_path" "$target_dir"; then
        return 1
    fi

    if [ "${NO_GIT_MUTATIONS:-false}" = "true" ]; then
        return 0
    fi

    # Semgrep scans tracked files by default for the established language suites.
    (cd "$target_dir" && \
        git init -q && \
        git config user.email template-tests@example.invalid && \
        git config user.name "Template Tests" && \
        git ls-files --cached --others --exclude-standard -z | xargs -0 git add -- && \
        git -c advice.ignoredHook=false commit -q -m "init")
}

cleanup_dir() {
    local dir="$1"

    if [ -z "$dir" ] || [ "$dir" = "/" ]; then
        log_fail "Refusing to remove unsafe directory: '$dir'"
        exit 1
    fi

    if [ -d "$dir" ]; then
        rm -rf "$dir"
    fi
}
