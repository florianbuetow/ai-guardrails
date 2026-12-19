#!/usr/bin/env bash
# Variables below are consumed by runner.sh, which sources this file.

set -euo pipefail

LANG_NAME="Rattle"
TEMPLATE_DIR="rattle-cli-base"
PROJECT_NAME="test-rattle-project"
COPIER_DATA=(
    "project_name=test-rattle-project"
    "crate_name=test_rattle_project"
    "project_description=Test Rattle CLI application"
    "author_name=Test Author"
    "author_email=test@example.com"
)
export LANG_NAME TEMPLATE_DIR PROJECT_NAME COPIER_DATA

check_prerequisites() {
    log_section "$LANG_NAME prerequisites"
    require_command copier "Install with: pip install copier"
    require_command just "Install from: https://github.com/casey/just#installation"
    require_command bazel "Install Bazelisk as bazel: https://bazel.build/install/bazelisk"
    require_command rustup "Install from: https://rustup.rs/"
    if [ "$(uname -sm)" != "Linux x86_64" ] || ! grep -qw avx2 /proc/cpuinfo; then
        log_fail "Rattle needs x86-64 Linux with AVX2; run just test-rattle-cli-base-contracts on other hosts"
        return 1
    fi
}
