#!/usr/bin/env bash

set -euo pipefail

uv run mojo run -I src tests/test_domain.mojo --only test_summarize_rejects_an_empty_list
