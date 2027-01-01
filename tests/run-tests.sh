#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# shellcheck source=/dev/null
source "$SCRIPT_DIR/lib/helpers.sh"
# shellcheck source=/dev/null
source "$SCRIPT_DIR/lib/runner.sh"

usage() {
    printf "Usage: %s <python-cli-base|python-colab-base|java-cli-base|go-cli-base|elixir-otp-base|cpp-cli-base|cpp-3dgame-base|godot-cpp-3dgame-base|unreal-cpp-3dgame-base|raspberry-pi-cpp-base|rust-cli-base|blood-cli-base|rattle-cli-base|kotlin-cli-base|scala-cli-base|clojure-cli-base|react-vite-typescript-base|mcp-server-typescript-base|node-typescript-cli-base|shellscripts-base|arm64-macos-cli-base|switftmac|mmix-cli-base|mojo-cli-base|ai-docs|ai-review|all> [baseline]\n" "$0"
    printf "  Add 'baseline' to run only project generation + just ci (skip violation tests)\n"
}

if [ "$#" -lt 1 ] || [ "$#" -gt 2 ]; then
    usage
    exit 1
fi

# Second argument selects test mode: "all" (default) or "baseline"
export TEST_MODE="${2:-all}"
if [ "$TEST_MODE" != "all" ] && [ "$TEST_MODE" != "baseline" ]; then
    printf "Unknown test mode: %s (expected 'all' or 'baseline')\n" "$TEST_MODE"
    usage
    exit 1
fi

case "$1" in
    python-cli-base|python-colab-base|java-cli-base|go-cli-base|elixir-otp-base|cpp-cli-base|cpp-3dgame-base|godot-cpp-3dgame-base|unreal-cpp-3dgame-base|raspberry-pi-cpp-base|rust-cli-base|blood-cli-base|rattle-cli-base|kotlin-cli-base|scala-cli-base|clojure-cli-base|react-vite-typescript-base|mcp-server-typescript-base|node-typescript-cli-base|shellscripts-base|arm64-macos-cli-base|switftmac|mmix-cli-base|mojo-cli-base|ai-docs|ai-review)
        languages=("$1")
        ;;
    all)
        languages=(python-cli-base python-colab-base java-cli-base go-cli-base elixir-otp-base cpp-cli-base cpp-3dgame-base godot-cpp-3dgame-base unreal-cpp-3dgame-base raspberry-pi-cpp-base rust-cli-base blood-cli-base kotlin-cli-base scala-cli-base clojure-cli-base react-vite-typescript-base mcp-server-typescript-base node-typescript-cli-base shellscripts-base arm64-macos-cli-base switftmac mmix-cli-base mojo-cli-base ai-docs ai-review)
        ;;
    *)
        usage
        exit 1
        ;;
esac

requested_count=${#languages[@]}
passed_languages=0

for lang in "${languages[@]}"; do
    case "$lang" in
        raspberry-pi-cpp-base) runner="test_raspberry_pi_cpp.py" ;;
        godot-cpp-3dgame-base) runner="test_godot_cpp.py" ;;
        unreal-cpp-3dgame-base) runner="test_unreal_cpp.py" ;;
        *) runner="" ;;
    esac
    if [ -n "$runner" ]; then
        runner_args=()
        if [ "$TEST_MODE" = "baseline" ]; then
            runner_args+=(--baseline)
        fi
        if ! python3 "$SCRIPT_DIR/$runner" ${runner_args[@]+"${runner_args[@]}"}; then
            log_fail "$lang tests failed — aborting"
            exit 1
        fi
        passed_languages=$((passed_languages + 1))
        continue
    fi
    if [ "$lang" = "mmix-cli-base" ]; then
        mmix_args=()
        if [ "$TEST_MODE" = "baseline" ]; then
            mmix_args+=(--baseline)
        fi
        if ! python3 "$SCRIPT_DIR/test_mmix.py" ${mmix_args[@]+"${mmix_args[@]}"}; then
            log_fail "$lang tests failed — aborting"
            exit 1
        fi
        passed_languages=$((passed_languages + 1))
        continue
    fi
    if [ "$lang" = "ai-review" ]; then
        if ! bash "$SCRIPT_DIR/test_ai_review_install.sh" || ! bash "$SCRIPT_DIR/test_ai_review_runner.sh"; then
            log_fail "$lang tests failed — aborting"
            exit 1
        fi
        passed_languages=$((passed_languages + 1))
        continue
    fi
    # ai-docs has no generated CI or violations; its suite tests the installer.
    if [ "$lang" = "ai-docs" ]; then
        if ! python3 "$SCRIPT_DIR/test_ai_docs.py"; then
            log_fail "$lang tests failed — aborting"
            exit 1
        fi
        passed_languages=$((passed_languages + 1))
        continue
    fi
    lang_config="$SCRIPT_DIR/languages/$lang.sh"

    if [ ! -f "$lang_config" ]; then
        log_fail "Missing language config: $lang_config"
        exit 1
    fi

    if ! (LANG_CONFIG_FILE="$lang_config" LANG_SLUG="$lang" run_language_tests); then
        log_fail "$lang tests failed — aborting"
        exit 1
    fi

    passed_languages=$((passed_languages + 1))
done

log_section "Final summary"
printf "Languages passed: %d/%d\n" "$passed_languages" "$requested_count"
log_pass "All requested language test suites passed"
exit 0
