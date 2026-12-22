#!/bin/sh
set -eu

if [ "$#" -ne 1 ]; then
  printf 'usage: %s FILE\n' "$0" >&2
  exit 1
fi

shellcheck --severity=style --external-sources --source-path=SCRIPTDIR "$1"
