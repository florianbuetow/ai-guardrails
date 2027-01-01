#!/bin/bash

# Check if target directory parameter is provided
if [ -z "$1" ]; then
  printf "Error: Target directory parameter required\n"
  printf "Usage: %s <target-directory>\n" "$0"
  exit 1
fi

TARGET_DIR="$1"

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SETUP_SCRIPT="$SCRIPT_DIR/setup-project.sh"

# Check if setup-project.sh exists
if [ ! -f "$SETUP_SCRIPT" ]; then
  printf "✗ Error: setup-project.sh not found: %s\n" "$SETUP_SCRIPT"
  exit 1
fi

# Execute setup-project.sh with python-colab-base template
"$SETUP_SCRIPT" --template python-colab-base --target "$TARGET_DIR"

EXIT_CODE=$?

if [ $EXIT_CODE -eq 0 ]; then
  echo ""
  printf "✓ Project setup complete!\n"
  echo ""
else
  echo ""
  printf "✗ Project setup failed\n"
  echo ""
  exit $EXIT_CODE
fi
