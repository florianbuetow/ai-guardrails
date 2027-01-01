#!/usr/bin/env bash
# Prints the extra `mojo build` flags AddressSanitizer needs on this host,
# one flag per line. Prints nothing when the default toolchain is sufficient.

set -euo pipefail

fail() {
    printf "\033[0;31m✗ %s\033[0m\n" "$1" >&2
    exit 1
}

case "$(uname -s)" in
    Darwin)
        # Mojo emits LLVM's AddressSanitizer ABI. Apple's Clang runtime
        # rejects that ABI at link time, so link Homebrew LLVM's runtime.
        if ! command -v brew >/dev/null 2>&1; then
            fail "brew is required for AddressSanitizer on macOS: https://brew.sh"
        fi
        if ! llvm_prefix="$(brew --prefix llvm)"; then
            fail "Homebrew LLVM is missing. Install with: brew install llvm"
        fi
        if [ ! -d "$llvm_prefix/lib/clang" ]; then
            fail "Homebrew LLVM is missing. Install with: brew install llvm"
        fi
        runtime="$(find "$llvm_prefix/lib/clang/" -name libclang_rt.asan_osx_dynamic.dylib -print | sort | tail -n 1)"
        if [ -z "$runtime" ]; then
            fail "libclang_rt.asan_osx_dynamic.dylib not found under $llvm_prefix/lib/clang"
        fi
        printf '%s\n' --shared-libasan -Xlinker "$runtime" -Xlinker -rpath -Xlinker "$(dirname "$runtime")"
        ;;
    Linux) ;;
    *)
        fail "AddressSanitizer is not configured for $(uname -s)"
        ;;
esac
