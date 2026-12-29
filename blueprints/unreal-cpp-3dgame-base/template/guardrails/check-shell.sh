#!/bin/sh
set -eu

shellcheck "$@"
shfmt -d "$@"
