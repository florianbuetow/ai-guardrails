#!/bin/bash
set -euo pipefail

fail() {
    printf '\033[31m%s\033[0m\n' "$1" >&2
    exit 1
}

[ "$(uname -s)" = Darwin ] || fail 'switftmac requires macOS.'
[ "$(uname -m)" = arm64 ] || fail 'Xcode 27 development requires Apple Silicon.'
version="$(sw_vers -productVersion)"
major="${version%%.*}"
remainder="${version#*.}"
minor="${remainder%%.*}"
[ -n "$major" ] && [ -n "$minor" ] || fail 'Cannot determine macOS version.'
if [ "$major" -lt 26 ] || { [ "$major" -eq 26 ] && [ "$minor" -lt 6 ]; }; then
    fail "Xcode 27 requires macOS 26.6 or newer; found $version. The application deployment target remains 26.0."
fi
command -v xcodebuild >/dev/null || fail 'Full Xcode 27 is required, not only Command Line Tools.'
xcode_version="$(xcodebuild -version)"
[ "$xcode_version" = $'Xcode 27.0\nBuild version 27A266a' ] || fail "Expected Xcode 27.0 (27A266a); found: $xcode_version"
swift_version="$(xcrun swiftc --version)"
case "$swift_version" in
    *'Swift version 6.4'*) ;;
    *) fail "Expected the bundled Swift 6.4 compiler; found: $swift_version" ;;
esac
verify_usage_output() {
    local expected="$1"
    shift
    local output=""
    if output="$("$@" </dev/null 2>&1)"; then
        :
    fi
    case "$output" in
        *"$expected"*) return 0 ;;
        *) return 1 ;;
    esac
}

for tool in swift swiftc swift-format xccov xcresulttool llvm-cov llvm-profdata docc lldb xctrace notarytool stapler lipo; do
    tool_path="$(xcrun --find "$tool" 2>/dev/null)" || fail "Missing Xcode toolchain tool: $tool (install Xcode 27.0 27A266a)"
    case "$tool" in
        xccov) "$tool_path" help </dev/null >/dev/null 2>&1 || fail "Xcode toolchain tool failed to execute: $tool" ;;
        docc) "$tool_path" --help </dev/null >/dev/null 2>&1 || fail "Xcode toolchain tool failed to execute: $tool" ;;
        xctrace) "$tool_path" version </dev/null >/dev/null 2>&1 || fail "Xcode toolchain tool failed to execute: $tool" ;;
        stapler) verify_usage_output 'Usage: stapler' "$tool_path" -h || fail "Xcode toolchain tool failed to execute: $tool" ;;
        lipo) "$tool_path" -info /usr/bin/true </dev/null >/dev/null 2>&1 || fail "Xcode toolchain tool failed to execute: $tool" ;;
        *) "$tool_path" --version </dev/null >/dev/null 2>&1 || fail "Xcode toolchain tool failed to execute: $tool" ;;
    esac
done
for tool in git just curl tar unzip shasum plutil codesign open leaks vmmap ditto; do
    command -v "$tool" >/dev/null 2>&1 || fail "Missing prerequisite: $tool"
    case "$tool" in
        unzip) "$tool" -v </dev/null >/dev/null 2>&1 || fail "Prerequisite failed to execute: $tool" ;;
        plutil) "$tool" -help </dev/null >/dev/null 2>&1 || fail "Prerequisite failed to execute: $tool" ;;
        codesign) "$tool" -d /usr/bin/true </dev/null >/dev/null 2>&1 || fail "Prerequisite failed to execute: $tool" ;;
        leaks | vmmap) "$tool" --help </dev/null >/dev/null 2>&1 || fail "Prerequisite failed to execute: $tool" ;;
        open) verify_usage_output 'Usage: open' "$tool" -h || fail "Prerequisite failed to execute: $tool" ;;
        ditto) verify_usage_output 'Usage: ditto' "$tool" -h || fail "Prerequisite failed to execute: $tool" ;;
        *) "$tool" --version </dev/null >/dev/null 2>&1 || fail "Prerequisite failed to execute: $tool" ;;
    esac
done
printf '\033[32mHost toolchain verified\033[0m\n'
