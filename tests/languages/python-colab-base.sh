#!/usr/bin/env bash
# shellcheck disable=SC2034 # Variables consumed by runner.sh which sources this file

set -euo pipefail

LANG_NAME="Python Colab"
TEMPLATE_DIR="python-colab-base"
PROJECT_NAME="test-cli-project"
COPIER_DATA=(
    "project_name=test-cli-project"
    "package_name=test_cli_project"
    "project_description=Test Python Colab project"
    "python_version=3.12"
    "author_name=Test Author"
    "author_email=test@example.com"
    "coverage_threshold=80"
)

check_prerequisites() {
    log_section "$LANG_NAME prerequisites"
    require_command copier "Install with: pip install copier"
    require_command just "Install from: https://github.com/casey/just#installation"
    require_command uv "Install from: https://docs.astral.sh/uv/getting-started/installation/"
}

score_grade() {
    local project_dir="$1"
    python3 -c 'import json, sys; print(json.load(open(sys.argv[1]))["grade"])' "$project_dir/reports/score/score.json"
}

score_rule_count() {
    local project_dir="$1"
    local rule_prefix="$2"
    python3 -c '
import json
import sys

report = json.load(open(sys.argv[1]))
prefix = sys.argv[2]
total = 0
for check in report["checks"].values():
    for rule_id, count in check["violations"].items():
        if rule_id == prefix or rule_id.startswith(prefix):
            total += count
print(total)
' "$project_dir/reports/score/score.json" "$rule_prefix"
}

test_colab_and_browser_scripts() {
    local project_dir="$1"
    local stub_dir colab_log browser_log

    log_section "Python Colab: local run + notebook run"
    if ! (cd "$project_dir" && just run >/dev/null); then
        log_fail "just run failed on generated project"
        return 1
    fi
    if ! (cd "$project_dir" && just run notebooks/explore.py >/dev/null); then
        log_fail "just run notebooks/explore.py failed on generated project"
        return 1
    fi
    log_pass "just run works for both src/main.py and notebooks/explore.py"

    log_section "Python Colab: simulated colab CLI and browser picker"
    stub_dir="$(mktemp -d)"
    colab_log="$stub_dir/colab.log"
    browser_log="$stub_dir/browser.log"
    : > "$colab_log"
    : > "$browser_log"

    cat > "$stub_dir/colab" <<EOF
#!/usr/bin/env bash
printf '%s\n' "\$*" >> "$colab_log"
case "\${1:-}" in
    sessions)
        printf 'test-cli-project\n'
        ;;
    url)
        printf 'https://colab.research.google.com/drive/mock-session\n'
        ;;
esac
EOF
    chmod +x "$stub_dir/colab"

    cat > "$stub_dir/google-chrome" <<EOF
#!/usr/bin/env bash
printf '%s\n' "\$*" >> "$browser_log"
EOF
    chmod +x "$stub_dir/google-chrome"

    # 1. `just colab` with no args prints help
    if ! (cd "$project_dir" && PATH="$stub_dir:$PATH" just colab | grep -F "just colab open" >/dev/null); then
        log_fail "just colab with no args did not print subcommand help"
        rm -rf "$stub_dir"
        return 1
    fi

    # 2. Invalid accelerator must fail fast
    if (cd "$project_dir" && PATH="$stub_dir:$PATH" just colab up INVALID_GPU >/dev/null 2>&1); then
        log_fail "just colab up INVALID_GPU should have failed fast"
        rm -rf "$stub_dir"
        return 1
    fi

    # 3. Valid persistent session up + check
    if ! (cd "$project_dir" && PATH="$stub_dir:$PATH" just colab check >/dev/null); then
        log_fail "just colab check failed with stubbed colab CLI"
        rm -rf "$stub_dir"
        return 1
    fi
    if ! (cd "$project_dir" && PATH="$stub_dir:$PATH" just colab up T4 >/dev/null); then
        log_fail "just colab up T4 failed with stubbed colab CLI"
        rm -rf "$stub_dir"
        return 1
    fi
    if ! grep -F "new -s test-cli-project --gpu T4" "$colab_log" >/dev/null; then
        log_fail "colab new did not receive expected session and GPU flags"
        rm -rf "$stub_dir"
        return 1
    fi

    # 4. `just colab open` invokes browser picker and launches selected browser
    if ! (cd "$project_dir" && printf '1\n' | PATH="$stub_dir:$PATH" BROWSER_DETECT_OS=Linux just colab open >/dev/null); then
        log_fail "just colab open failed with stubbed browser"
        rm -rf "$stub_dir"
        return 1
    fi
    # Wait briefly for backgrounded browser stub to write its log
    local wait_attempts=0
    while [ "$wait_attempts" -lt 20 ] && ! grep -F "https://colab.research.google.com/drive/mock-session" "$browser_log" >/dev/null 2>&1; do
        sleep 0.1
        wait_attempts=$((wait_attempts + 1))
    done
    if ! grep -F "https://colab.research.google.com/drive/mock-session" "$browser_log" >/dev/null; then
        log_fail "open-browser.sh did not launch selected browser with Colab URL"
        rm -rf "$stub_dir"
        return 1
    fi

    # 5. Out-of-range browser selection fails fast
    if (cd "$project_dir" && printf '99\n' | PATH="$stub_dir:$PATH" BROWSER_DETECT_OS=Linux bash scripts/open-browser.sh "https://example.com" >/dev/null 2>&1); then
        log_fail "open-browser.sh accepted out-of-range selection"
        rm -rf "$stub_dir"
        return 1
    fi

    # 6. `just colab-run notebooks/explore.py T4` exports .ipynb, runs, and tears down
    if ! (cd "$project_dir" && PATH="$stub_dir:$PATH" just colab-run notebooks/explore.py T4 >/dev/null); then
        log_fail "just colab-run notebooks/explore.py T4 failed with stubbed colab CLI"
        rm -rf "$stub_dir"
        return 1
    fi
    if [ ! -f "$project_dir/reports/notebooks/explore.ipynb" ]; then
        log_fail "colab-run did not export reports/notebooks/explore.ipynb"
        rm -rf "$stub_dir"
        return 1
    fi
    if ! grep -F "exec -s test-cli-project-run-" "$colab_log" >/dev/null || ! grep -F "stop -s test-cli-project-run-" "$colab_log" >/dev/null; then
        log_fail "colab-run did not execute and stop the ephemeral session"
        rm -rf "$stub_dir"
        return 1
    fi

    rm -rf "$stub_dir" "$project_dir/reports/notebooks/explore.ipynb"
    log_pass "Simulated colab CLI and cross-platform browser picker tests passed"
    return 0
}

post_baseline_tests() {
    local project_dir="$1"
    local grade count entry violation_name expected_id violation_dir backup_dir

    if ! test_colab_and_browser_scripts "$project_dir"; then
        return 1
    fi

    # --- 1. Baseline: the clean project scores exactly 100 ---
    log_section "Python Colab scorer: baseline grade"
    if ! (cd "$project_dir" && UV_EXCLUDE_NEWER="2099-01-01" just score); then
        log_fail "just score failed on the clean project"
        return 1
    fi
    grade="$(score_grade "$project_dir")"
    if [ "$grade" != "100" ]; then
        log_fail "Clean project grade is $grade, expected 100"
        return 1
    fi
    log_pass "Clean project scores 100"

    # --- 2. Determinism: reruns are byte-identical ---
    log_section "Python Colab scorer: determinism"
    local first_report
    first_report="$(mktemp)"
    cp "$project_dir/reports/score/score.json" "$first_report"
    if ! (cd "$project_dir" && UV_EXCLUDE_NEWER="2099-01-01" just score >/dev/null); then
        log_fail "Second just score run failed"
        rm "$first_report"
        return 1
    fi
    if ! cmp -s "$first_report" "$project_dir/reports/score/score.json"; then
        log_fail "score.json is not byte-identical across reruns"
        rm "$first_report"
        return 1
    fi
    rm "$first_report"
    log_pass "score.json byte-identical across reruns"

    # --- 3. Representative injections: one per tool family + Colab rules ---
    local injections=(
        "no-default-values:semgrep/no-default-parameter-values"
        "colab-import-in-src:semgrep/no-colab-import-in-src"
        "hardcoded-content-path:semgrep/no-hardcoded-content-path"
        "security-hardcoded-password:bandit/B105"
        "typecheck-wrong-return-type:mypy/return-value"
        "style-bad-formatting:ruff-format/would-reformat"
        "deptry-undeclared-import:deptry/DEP001"
    )
    for entry in "${injections[@]}"; do
        violation_name="${entry%%:*}"
        expected_id="${entry#*:}"
        violation_dir="$REPO_ROOT/violations/python-colab-base/$violation_name"
        log_section "Python Colab scorer: violation $violation_name"
        backup_dir="$(mktemp -d)"
        inject_violation "$violation_dir" "$project_dir" "$backup_dir"
        (cd "$project_dir" && git add -A)
        if ! (cd "$project_dir" && UV_EXCLUDE_NEWER="2099-01-01" just score); then
            log_fail "just score aborted (should have scored) with $violation_name injected"
            restore_violation "$violation_dir" "$project_dir" "$backup_dir"
            return 1
        fi
        grade="$(score_grade "$project_dir")"
        count="$(score_rule_count "$project_dir" "$expected_id")"
        restore_violation "$violation_dir" "$project_dir" "$backup_dir"
        (cd "$project_dir" && git reset -q --hard HEAD && git clean -qfd)
        if [ "$grade" -ge 100 ]; then
            log_fail "Grade $grade did not drop below 100 for $violation_name"
            return 1
        fi
        if [ "$count" -lt 1 ]; then
            log_fail "Expected rule id $expected_id absent for $violation_name"
            return 1
        fi
        log_pass "$violation_name: grade $grade, $expected_id count $count"
    done

    return 0
}
