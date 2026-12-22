#!/usr/bin/env bash
# Installs the pinned toolchain inside the x86-64 container of the Colima VM. Runs as root. Safe to run again.

set -euo pipefail

BAZELISK_VERSION="1.31.0"
BAZELISK_SHA256="37c6c243a5a0d2cb6a16a74012c108c47ae9eb5c0455251881e66e7f393a4ce1"
JUST_VERSION="1.59.0"
JUST_SHA256="409044617b6f06517c1035e55ca38c8c856ff8b650e41bc2aa1ef82d5903a23e"
RUSTUP_VERSION="1.29.4"
RUSTUP_SHA256="dd881cd289f588cae10e098b675fe77e2dc66cba7246a2ef2381f33a0f363c13"
SEMGREP_VERSION="1.189.0"
CODESPELL_VERSION="2.4.3"

fail() {
    printf "\033[0;31mx %s\033[0m\n" "$1" >&2
    exit 1
}

step() {
    printf "\033[0;34m- %s\033[0m\n" "$1"
}

[ "$(uname -sm)" = "Linux x86_64" ] || fail "provision-vm.sh must run inside the x86-64 Linux container, not on $(uname -sm)."
grep -qw avx2 /proc/cpuinfo || fail "The container's processor has no AVX2. Rosetta provides it from macOS 15."
[ "$(id -u)" -eq 0 ] || fail "provision-vm.sh must run as root."

download() {
    local url="$1" sha256="$2" target="$3"
    curl -fsSL -o "$target" "$url"
    printf '%s  %s\n' "$sha256" "$target" | sha256sum -c - >/dev/null || fail "Checksum mismatch for $url"
}

step "Installing system packages"
apt-get update -qq
DEBIAN_FRONTEND=noninteractive apt-get install -y -qq --no-install-recommends \
    bash ca-certificates coreutils curl g++ gcc git make python3 python3-venv rsync

if [ ! -x /usr/local/bin/bazel ]; then
    step "Installing Bazelisk ${BAZELISK_VERSION}"
    download "https://github.com/bazelbuild/bazelisk/releases/download/v${BAZELISK_VERSION}/bazelisk-linux-amd64" \
        "$BAZELISK_SHA256" /tmp/bazelisk
    install -m 0755 /tmp/bazelisk /usr/local/bin/bazel
fi

if [ ! -x /usr/local/bin/just ]; then
    step "Installing just ${JUST_VERSION}"
    download "https://github.com/casey/just/releases/download/${JUST_VERSION}/just-${JUST_VERSION}-x86_64-unknown-linux-musl.tar.gz" \
        "$JUST_SHA256" /tmp/just.tar.gz
    tar -xzf /tmp/just.tar.gz -C /tmp just
    install -m 0755 /tmp/just /usr/local/bin/just
fi

if ! id rattle >/dev/null 2>&1; then
    step "Creating the rattle user"
    useradd --create-home --shell /bin/bash rattle
fi

if [ ! -x /home/rattle/.cargo/bin/rustup ]; then
    step "Installing rustup ${RUSTUP_VERSION}"
    download "https://static.rust-lang.org/rustup/archive/${RUSTUP_VERSION}/x86_64-unknown-linux-gnu/rustup-init" \
        "$RUSTUP_SHA256" /tmp/rustup-init
    chmod 0755 /tmp/rustup-init
    runuser -u rattle -- env HOME=/home/rattle /tmp/rustup-init -y --no-modify-path --profile minimal --default-toolchain none
fi

if [ ! -x /opt/tools/bin/semgrep ]; then
    step "Installing semgrep ${SEMGREP_VERSION} and codespell ${CODESPELL_VERSION}"
    python3 -m venv /opt/tools
    /opt/tools/bin/pip install -q --no-cache-dir "semgrep==${SEMGREP_VERSION}" "codespell==${CODESPELL_VERSION}"
fi

# The semgrep launcher starts semgrep-core under the name osemgrep, and Rosetta does not pass that name on.
# pysemgrep is the same CLI without that step.
ln -sf pysemgrep /opt/tools/bin/semgrep

printf "\033[0;32m> Container toolchain provisioned\033[0m\n"
