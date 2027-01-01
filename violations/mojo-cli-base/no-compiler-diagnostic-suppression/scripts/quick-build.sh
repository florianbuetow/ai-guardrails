#!/usr/bin/env bash

set -euo pipefail

uv run mojo build --disable-warnings -I src -o build/quick src/main.mojo
