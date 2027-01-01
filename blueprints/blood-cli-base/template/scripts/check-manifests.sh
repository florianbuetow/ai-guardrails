#!/usr/bin/env sh
# Manifest policy: the compiler pin is exact, every package declares its
# capability ceiling, and the application and domain packages hold none.
set -eu

fail() {
    printf 'FAIL: %s\n' "$1" >&2
    exit 1
}

if [ ! -f workspace.blood ]; then
    fail "workspace.blood is missing"
fi

if ! grep -Eq '^[[:space:]]*toolchain:[[:space:]]*"[0-9]+\.[0-9]+\.[0-9]+"[[:space:]]*$' workspace.blood; then
    fail "workspace.blood must pin one exact compiler version with toolchain: \"X.Y.Z\""
fi

for layer in cli application domain; do
    if [ ! -f "src/$layer/package.blood" ]; then
        fail "src/$layer/package.blood is missing"
    fi
done

manifests="$(find src -name package.blood | sort)"

for manifest in $manifests; do
    if ! grep -Eq '^[[:space:]]*caps:' "$manifest"; then
        fail "$manifest must declare caps; a package without caps may use every host service"
    fi
done

for layer in application domain; do
    if ! grep -Eq '^[[:space:]]*caps:[[:space:]]*\[\][[:space:]]*$' "src/$layer/package.blood"; then
        fail "src/$layer/package.blood must declare caps: [] so only the cli package reaches the host"
    fi
done

printf 'PASS: compiler pin and package capability ceilings are declared\n'
