#!/usr/bin/env bash
# Runs inside the x86-64 container of the Colima VM: copies the mounted project into the container and runs just ci.
#
#   scripts/vm-ci.sh <host project path> <project name>
#
# vendor/ (the bootstrapped toolchain) stays in the container between runs.

set -euo pipefail

[ "$#" -eq 2 ] || { printf "Usage: scripts/vm-ci.sh <host project path> <project name>\n" >&2; exit 1; }

source_dir="$1"
work_dir="$HOME/$2"
export PATH="$HOME/.cargo/bin:/opt/tools/bin:$PATH"

mkdir -p "$work_dir"
rsync -a --delete --exclude '/vendor/' --exclude '/bazel-*' "$source_dir/" "$work_dir/"
cd "$work_dir"
just ci
