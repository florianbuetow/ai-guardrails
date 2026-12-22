#!/usr/bin/env bash
# Manages the pinned Rattle toolchain and the formatter.
#
#   scripts/rattle.sh host           Check for x86-64 Linux with AVX2 and enough memory
#   scripts/rattle.sh fetch          Clone the pinned Rattle commit into vendor/rattle
#   scripts/rattle.sh verify         Check that vendor/rattle is the pinned, unmodified commit
#   scripts/rattle.sh bootstrap      Build vendor/rattle/rattle/build/rattle (hours on first run)
#   scripts/rattle.sh format         Format every .rt file in place
#   scripts/rattle.sh format-check   Fail if any .rt file is not formatted

set -euo pipefail

RATTLE_REPOSITORY="https://github.com/anthropics/rattle.git"
RATTLE_COMMIT="3237c1496bb7566637d2bacf51c67d8c984d4e56"
MINIMUM_MEMORY_KIB=16777216

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
vendor="$root/vendor/rattle"
compiler="$vendor/rattle/build/rattle"

fail() {
    printf "\033[0;31mx %s\033[0m\n" "$1" >&2
    exit 1
}

check_host() {
    [ "$(uname -s)" = "Linux" ] || fail "Rattle runs only on Linux; this host is $(uname -s). On Apple Silicon macOS, 'just vm-ci' runs it in an x86-64 Colima container."
    [ "$(uname -m)" = "x86_64" ] || fail "Rattle runs only on x86-64; this host is $(uname -m)."
    grep -qw avx2 /proc/cpuinfo || fail "Rattle needs a processor with AVX2."
    local memory_kib
    memory_kib="$(awk '/^MemTotal:/ { print $2 }' /proc/meminfo)"
    [ -n "$memory_kib" ] || fail "Could not read MemTotal from /proc/meminfo."
    [ "$memory_kib" -ge "$MINIMUM_MEMORY_KIB" ] || fail "Rattle needs at least 16 GiB of memory; this host has ${memory_kib} KiB."
}

verify() {
    [ -d "$vendor/.git" ] || fail "vendor/rattle is missing. Run 'just init'."
    local head
    head="$(git -C "$vendor" rev-parse HEAD)"
    [ "$head" = "$RATTLE_COMMIT" ] || fail "vendor/rattle is at $head, expected the pinned commit $RATTLE_COMMIT."
    local changes
    changes="$(git -C "$vendor" status --porcelain --untracked-files=no)"
    [ -z "$changes" ] || fail "vendor/rattle has local modifications:
$changes"
}

fetch() {
    if [ ! -d "$vendor/.git" ]; then
        mkdir -p "$vendor"
        git -C "$vendor" init -q
        git -C "$vendor" remote add origin "$RATTLE_REPOSITORY"
        git -C "$vendor" fetch -q --depth 1 origin "$RATTLE_COMMIT"
        git -C "$vendor" checkout -q --detach FETCH_HEAD
    fi
    verify
}

bootstrap() {
    verify
    if [ -x "$compiler" ]; then
        printf "Rattle compiler already built: %s\n" "$compiler"
        return
    fi
    command -v rustup >/dev/null 2>&1 || fail "rustup is required to bootstrap Rattle. Install it from https://rustup.rs"
    printf "Bootstrapping Rattle. This takes four to six hours and 32 GiB of memory on 12 cores.\n"
    (cd "$vendor/antt" && rustup target add x86_64-unknown-linux-musl)
    (cd "$vendor/rattle" && ./bootstrap.sh)
    [ -x "$compiler" ] || fail "Bootstrap finished without producing $compiler."
}

sources() {
    local files
    files="$(cd "$root" && find lib app -type f -name '*.rt' | sort)"
    [ -n "$files" ] || fail "No .rt source files found under lib/ or app/."
    printf "%s\n" "$files"
}

run_formatter() {
    (cd "$root" && bazel run --ui_event_filters=-info --noshow_progress @rattle//tools/format/cli:rattle_format -- "$@")
}

format() {
    local paths=()
    local file
    while IFS= read -r file; do
        paths+=("$root/$file")
    done < <(sources)
    run_formatter "${paths[@]}"
}

format_check() {
    local scratch
    scratch="$(mktemp -d)"
    trap 'rm -rf "$scratch"' RETURN
    local paths=()
    local file
    while IFS= read -r file; do
        mkdir -p "$scratch/$(dirname "$file")"
        cp "$root/$file" "$scratch/$file"
        paths+=("$scratch/$file")
    done < <(sources)
    run_formatter "${paths[@]}"
    local unformatted=0
    while IFS= read -r file; do
        if ! diff -u "$root/$file" "$scratch/$file"; then
            unformatted=1
        fi
    done < <(sources)
    [ "$unformatted" -eq 0 ] || fail "Some .rt files are not formatted. Run 'just code-format'."
}

[ "$#" -eq 1 ] || fail "Usage: scripts/rattle.sh <host|fetch|verify|bootstrap|format|format-check>"

case "$1" in
    host) check_host ;;
    fetch) fetch ;;
    verify) verify ;;
    bootstrap) bootstrap ;;
    format) format ;;
    format-check) format_check ;;
    *) fail "Unknown command: $1" ;;
esac
