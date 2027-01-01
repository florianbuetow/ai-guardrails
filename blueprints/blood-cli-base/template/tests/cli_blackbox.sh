#!/usr/bin/env sh
# Black-box test: run the built executable and compare its output.
set -eu

if [ "$#" -ne 1 ]; then
    printf 'usage: %s <path-to-executable>\n' "$0" >&2
    exit 1
fi

executable="$1"
expected="Hello, world!"

if [ ! -x "$executable" ]; then
    printf 'FAIL: %s is missing or not executable\n' "$executable" >&2
    exit 1
fi

actual="$("$executable")"

if [ "$actual" != "$expected" ]; then
    printf 'FAIL: expected "%s" but got "%s"\n' "$expected" "$actual" >&2
    exit 1
fi

printf 'PASS: the executable printed "%s" and exited 0\n' "$expected"
