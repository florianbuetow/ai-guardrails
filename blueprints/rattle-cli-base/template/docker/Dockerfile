# x86-64 Linux environment for the Rattle toolchain and the project's CI.
# Rattle needs AVX2, so the Docker host must provide it (natively or through its emulator).
FROM --platform=linux/amd64 debian:trixie-slim

ARG BAZELISK_VERSION=1.31.0
ARG BAZELISK_SHA256=37c6c243a5a0d2cb6a16a74012c108c47ae9eb5c0455251881e66e7f393a4ce1
ARG JUST_VERSION=1.59.0
ARG JUST_SHA256=409044617b6f06517c1035e55ca38c8c856ff8b650e41bc2aa1ef82d5903a23e
ARG RUSTUP_VERSION=1.29.4
ARG RUSTUP_SHA256=dd881cd289f588cae10e098b675fe77e2dc66cba7246a2ef2381f33a0f363c13
ARG SEMGREP_VERSION=1.189.0
ARG CODESPELL_VERSION=2.4.3

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        bash ca-certificates coreutils curl g++ gcc git make python3 python3-venv \
    && rm -rf /var/lib/apt/lists/*

RUN curl -fsSL -o /usr/local/bin/bazel \
        "https://github.com/bazelbuild/bazelisk/releases/download/v${BAZELISK_VERSION}/bazelisk-linux-amd64" \
    && printf '%s  %s\n' "${BAZELISK_SHA256}" /usr/local/bin/bazel | sha256sum -c - \
    && chmod +x /usr/local/bin/bazel

RUN curl -fsSL -o /tmp/just.tar.gz \
        "https://github.com/casey/just/releases/download/${JUST_VERSION}/just-${JUST_VERSION}-x86_64-unknown-linux-musl.tar.gz" \
    && printf '%s  %s\n' "${JUST_SHA256}" /tmp/just.tar.gz | sha256sum -c - \
    && tar -xzf /tmp/just.tar.gz -C /usr/local/bin just \
    && rm /tmp/just.tar.gz

ENV RUSTUP_HOME=/opt/rustup CARGO_HOME=/opt/cargo PATH=/opt/cargo/bin:/opt/tools/bin:$PATH
RUN curl -fsSL -o /tmp/rustup-init \
        "https://static.rust-lang.org/rustup/archive/${RUSTUP_VERSION}/x86_64-unknown-linux-gnu/rustup-init" \
    && printf '%s  %s\n' "${RUSTUP_SHA256}" /tmp/rustup-init | sha256sum -c - \
    && chmod +x /tmp/rustup-init \
    && /tmp/rustup-init -y --no-modify-path --profile minimal --default-toolchain none \
    && rm /tmp/rustup-init \
    && chmod -R a+w /opt/rustup /opt/cargo

RUN python3 -m venv /opt/tools \
    && /opt/tools/bin/pip install --no-cache-dir "semgrep==${SEMGREP_VERSION}" "codespell==${CODESPELL_VERSION}"

# The project is mounted from the host, so git sees another owner.
RUN git config --system --add safe.directory '*'
