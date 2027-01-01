#!/usr/bin/env bash
# shellcheck disable=SC2034 # Variables consumed by runner.sh which sources this file

set -euo pipefail

LANG_NAME="Mojo"
TEMPLATE_DIR="mojo-cli-base"
PROJECT_NAME="test-mojo-project"
COPIER_DATA=(
    "project_name=test-mojo-project"
    "package_name=test_mojo_project"
    "project_description=Test Mojo CLI application"
    "author_name=Test Author"
    "author_email=test@example.com"
)

check_prerequisites() {
    log_section "$LANG_NAME prerequisites"
    require_command copier "Install with: pip install copier"
    require_command just "Install from: https://github.com/casey/just#installation"
    require_command uv "Install from: https://docs.astral.sh/uv/getting-started/installation/"
    require_command semgrep "Install from: https://semgrep.dev/docs/getting-started/"
    require_command codespell "Install from: https://github.com/codespell-project/codespell#installation"
    require_command gitleaks "Install from: https://github.com/gitleaks/gitleaks#installing"
    require_command shellcheck "Install from: https://github.com/koalaman/shellcheck#installing"
    if [ "$(uname -s)" = "Darwin" ]; then
        require_command brew "Homebrew LLVM provides the AddressSanitizer runtime Mojo links on macOS: https://brew.sh"
    fi
}

# Every violation must fail for its intended reason, not just exit non-zero.
expected_violation_diagnostic() {
    case "$1" in
        arch-application-imports-cli) printf "%s" "must not import the cli layer" ;;
        arch-domain-imports-application) printf "%s" "must not import the application layer" ;;
        arch-domain-performs-io) printf "%s" "must not perform input or output" ;;
        arch-relative-import) printf "%s" "uses a relative import" ;;
        arch-unlayered-module) printf "%s" "belongs to no layer" ;;
        audit-vulnerable-dependency) printf "%s" "urllib3" ;;
        deps-stale-lockfile) printf "%s" "needs to be updated" ;;
        docs-missing-docstring) printf "%s" "missing a doc string" ;;
        docs-missing-raises-section) printf "%s" "has no 'Raises' in doc string" ;;
        no-checker-suppression) printf "%s" "mojo-cli-base.no-checker-suppression" ;;
        no-compiler-diagnostic-suppression) printf "%s" "mojo-cli-base.no-compiler-diagnostic-suppression" ;;
        no-default-values) printf "%s" "mojo-cli-base.no-default-parameter-values" ;;
        no-dict-get-with-default) printf "%s" "mojo-cli-base.no-dict-get-with-default" ;;
        no-optional-or-else) printf "%s" "mojo-cli-base.no-optional-or-else" ;;
        no-or-true) printf "%s" "mojo-cli-base.no-or-true-in-shell" ;;
        no-shellcheck-disable) printf "%s" "mojo-cli-base.no-shellcheck-disable" ;;
        no-skip-tests) printf "%s" "mojo-cli-base.no-skipped-tests" ;;
        no-swallowed-errors) printf "%s" "mojo-cli-base.no-swallowed-errors" ;;
        no-test-selection-flags) printf "%s" "mojo-cli-base.no-test-selection-flags" ;;
        no-unsafe-code) printf "%s" "mojo-cli-base.no-unsafe-code" ;;
        sanitize-heap-buffer-overflow) printf "%s" "AddressSanitizer: heap-buffer-overflow" ;;
        security-hardcoded-secret) printf "%s" "leaks found" ;;
        shell-unquoted-variable) printf "%s" "SC2086" ;;
        spell-typo-in-comment) printf "%s" "==> Receive" ;;
        style-bad-formatting) printf "%s" "would reformat" ;;
        test-empty-suite) printf "%s" "ran no tests" ;;
        test-failing-assertion) printf "%s" "tests/test_application.mojo failed" ;;
        test-skipped-at-runtime) printf "%s" "skipped 1 test(s)" ;;
        typecheck-broken-benchmark) printf "%s" "bench_domain.mojo" ;;
        typecheck-unreachable-code) printf "%s" "unreachable code" ;;
        typecheck-unused-variable) printf "%s" "was never used" ;;
        typecheck-wrong-return-type) printf "%s" "cannot implicitly convert 'Int' value to 'String'" ;;
        *) return 1 ;;
    esac
}

validate_violation_output() {
    local violation_name="$1"
    local check_output="$2"
    local expected

    if ! expected="$(expected_violation_diagnostic "$violation_name")"; then
        log_fail "$LANG_NAME violation '$violation_name' declares no expected diagnostic in tests/languages/mojo-cli-base.sh"
        return 1
    fi

    if ! printf "%s\n" "$check_output" | grep -F -- "$expected" >/dev/null; then
        log_fail "$LANG_NAME violation '$violation_name' failed without the expected diagnostic: $expected"
        printf "%s\n" "$check_output"
        return 1
    fi
}

post_baseline_tests() {
    local project_dir="$1"
    local binary="$project_dir/build/$PROJECT_NAME"
    local output
    local status

    log_section "$LANG_NAME CLI contract"

    if [ ! -x "$binary" ]; then
        log_fail "Generated project did not produce an executable at build/$PROJECT_NAME"
        return 1
    fi

    output="$("$binary" 1 2 3)"
    if [ "$output" != "count=3 sum=6 max=3" ]; then
        log_fail "Built CLI did not summarize its arguments (got: $output)"
        return 1
    fi

    status=0
    "$binary" >/dev/null 2>&1 || status=$?
    if [ "$status" != "1" ]; then
        log_fail "Built CLI did not exit 1 without arguments (got: $status)"
        return 1
    fi

    if ! output="$(cd "$project_dir" && just run 4 5 2>&1)"; then
        log_fail "just run failed"
        printf "%s\n" "$output"
        return 1
    fi
    if ! printf "%s\n" "$output" | grep -F "count=2 sum=9 max=5" >/dev/null; then
        log_fail "just run did not print the summary"
        printf "%s\n" "$output"
        return 1
    fi

    if ! output="$(cd "$project_dir" && just bench 2>&1)"; then
        log_fail "just bench failed"
        printf "%s\n" "$output"
        return 1
    fi
    if ! printf "%s\n" "$output" | grep -F "Benchmark Report (ns)" >/dev/null; then
        log_fail "just bench did not print a std.benchmark report"
        printf "%s\n" "$output"
        return 1
    fi

    log_pass "Generated project builds, runs and benchmarks a CLI with the expected exit contract"
}
