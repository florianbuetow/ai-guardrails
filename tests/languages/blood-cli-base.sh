#!/usr/bin/env bash
# shellcheck disable=SC2034 # Variables consumed by runner.sh which sources this file

set -euo pipefail

LANG_NAME="Blood"
TEMPLATE_DIR="blood-cli-base"
PROJECT_NAME="test-blood-project"
COPIER_DATA=(
    "project_name=test-blood-project"
    "package_name=test_blood_project"
    "project_description=Test Blood CLI application"
    "author_name=Test Author"
    "author_email=test@example.com"
)

check_prerequisites() {
    log_section "$LANG_NAME prerequisites"
    require_command copier "Install with: pip install copier"
    require_command just "Install from: https://github.com/casey/just#installation"
    require_command blood "Install from: https://github.com/anomalyco/blood#get-started"
}

# Each violation must fail for its own reason, not an incidental one.
validate_violation_output() {
    local violation="$1"
    local output="$2"
    local expected
    case "$violation" in
        architecture-dependency-cycle) expected='dependency cycle' ;;
        architecture-upward-import) expected='undeclared_dep' ;;
        deadcode-unreachable-function) expected='test_blood_project.domain.farewell' ;;
        deps-unlocked-dependency) expected='has no locked entry' ;;
        domain-must-be-pure) expected='blood-cli-base.domain-must-be-pure' ;;
        lint-advice-trivial-alias) expected='lint[trivial_alias]' ;;
        lint-advice-unused-needs) expected='lint[unused_needs]' ;;
        lint-assertless-test) expected='lint[assertless_test]' ;;
        lint-silent-catch) expected='lint[silent_catch]' ;;
        lint-unused-local) expected='lint[unused_local]' ;;
        no-debug-output) expected='blood-cli-base.no-debug-output' ;;
        no-default-fallbacks) expected='blood-cli-base.no-default-fallbacks' ;;
        no-ffi) expected='blood-cli-base.no-ffi' ;;
        no-lint-suppression) expected='blood-cli-base.no-lint-suppression' ;;
        no-shellcheck-disable) expected='blood-cli-base.no-shellcheck-disable' ;;
        no-silent-error-discard) expected='blood-cli-base.no-silent-error-discard' ;;
        no-skip-tests) expected='blood-cli-base.no-skip-tests' ;;
        no-toolchain-override) expected='blood-cli-base.no-toolchain-override' ;;
        security-application-caps) expected='must declare caps: []' ;;
        security-missing-caps) expected='must declare caps;' ;;
        security-unpinned-toolchain) expected='must pin one exact compiler version' ;;
        shell-unquoted-variable) expected='SC2086' ;;
        spell-typo-in-comment) expected='recieve' ;;
        test-cli-wrong-output) expected='FAIL: expected "Hello, world!"' ;;
        test-failing-assertion) expected='failed=1' ;;
        typecheck-type-mismatch) expected='type_mismatch' ;;
        *)
            log_fail "Unknown Blood violation: $violation"
            return 1
            ;;
    esac

    if ! printf "%s\n" "$output" | grep -F -- "$expected" >/dev/null; then
        log_fail "Blood violation '$violation' failed without the expected diagnostic: $expected"
        printf "%s\n" "$output"
        return 1
    fi
}
