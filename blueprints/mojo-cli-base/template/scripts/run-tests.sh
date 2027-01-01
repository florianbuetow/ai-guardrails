#!/usr/bin/env bash
# Runs every tests/test_*.mojo file. Mojo has no test runner: each test file
# is a program whose main() runs a std.testing TestSuite.
#
# Usage: scripts/run-tests.sh <plain|address|thread>
#   plain    compile and run each test file with warnings as errors
#   address  build each test file with AddressSanitizer, then run it
#   thread   build each test file with ThreadSanitizer, then run it

set -euo pipefail

fail() {
    printf "\033[0;31m✗ %s\033[0m\n" "$1" >&2
    exit 1
}

if [ "$#" -ne 1 ]; then
    fail "usage: scripts/run-tests.sh <plain|address|thread>"
fi

mode="$1"
build_flags=()
case "$mode" in
    plain) ;;
    address)
        build_flags=(--sanitize=address -g1)
        runtime_flags="$(scripts/asan-runtime.sh)"
        while IFS= read -r flag; do
            if [ -n "$flag" ]; then
                build_flags+=("$flag")
            fi
        done <<<"$runtime_flags"
        ;;
    thread)
        build_flags=(--sanitize=thread -g1)
        ;;
    *)
        fail "unknown mode '$mode' (expected plain, address or thread)"
        ;;
esac

shopt -s nullglob
test_files=(tests/test_*.mojo)
if [ "${#test_files[@]}" -eq 0 ]; then
    fail "no tests/test_*.mojo files found"
fi

for test_file in "${test_files[@]}"; do
    name="$(basename "$test_file" .mojo)"
    printf "\033[0;34m--- %s (%s) ---\033[0m\n" "$test_file" "$mode"

    if [ "$mode" = "plain" ]; then
        if ! output="$(uv run mojo run --Werror -I src "$test_file" 2>&1)"; then
            printf '%s\n' "$output"
            fail "$test_file failed"
        fi
    else
        binary="build/tests/$mode/$name"
        mkdir -p "$(dirname "$binary")"
        uv run mojo build --Werror "${build_flags[@]}" -I src -o "$binary" "$test_file"
        if ! output="$("$binary" 2>&1)"; then
            printf '%s\n' "$output"
            fail "$test_file failed under the $mode sanitizer"
        fi
    fi
    printf '%s\n' "$output"

    if ! [[ "$output" =~ ([0-9]+)\ tests\ run ]]; then
        fail "$test_file printed no TestSuite summary"
    fi
    if [ "${BASH_REMATCH[1]}" -eq 0 ]; then
        fail "$test_file ran no tests"
    fi
    if ! [[ "$output" =~ ([0-9]+)\ skipped ]]; then
        fail "$test_file printed no skip count"
    fi
    if [ "${BASH_REMATCH[1]}" -ne 0 ]; then
        fail "$test_file skipped ${BASH_REMATCH[1]} test(s)"
    fi
done
