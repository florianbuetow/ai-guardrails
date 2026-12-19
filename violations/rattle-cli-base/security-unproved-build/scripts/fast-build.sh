#!/usr/bin/env bash
set -euo pipefail
vendor/rattle/rattle/build/rattle build --unproved --crate-name app --output build/app app/src/main.rt
