#!/bin/bash
set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Default values
TEMPLATE_NAME=""
TARGET_DIR="."
BUNDLE_IDENTIFIER=""

# Parse command line arguments
while [[ $# -gt 0 ]]; do
  case $1 in
    --template)
      TEMPLATE_NAME="$2"
      shift 2
      ;;
    --target)
      TARGET_DIR="$2"
      shift 2
      ;;
    *)
      echo -e "${RED}Error: Unknown option: $1${NC}"
      echo "Usage: $0 --template <template-name> [--target <directory>]"
      exit 1
      ;;
  esac
done

# Validate required parameters
if [ -z "$TEMPLATE_NAME" ]; then
  echo -e "${RED}Error: --template is required${NC}"
  echo "Usage: $0 --template <template-name> [--target <directory>]"
  exit 1
fi

# Determine paths
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
TEMPLATE_PATH="$REPO_ROOT/blueprints/$TEMPLATE_NAME"

# Check if template exists
if [ ! -d "$TEMPLATE_PATH" ]; then
  echo -e "${RED}Error: Template not found: $TEMPLATE_PATH${NC}"
  echo ""
  echo "Available templates:"
  for template_dir in "$REPO_ROOT/blueprints/"*; do
    if [ -d "$template_dir" ]; then
      echo "  - $(basename "$template_dir")"
    fi
  done
  echo ""
  exit 1
fi

# ai-review augments an existing project rather than creating a project directory.
if [ "$TEMPLATE_NAME" = "ai-review" ]; then
  printf "%bError: ai-review is additive; run setup-project-ai-review-claude.sh (alias: newaireview) inside the target directory%b\n" "$RED" "$NC"
  exit 1
fi

# ai-docs adds docs/ to an existing directory instead of creating a project
if [ "$TEMPLATE_NAME" = "ai-docs" ]; then
  printf "%bError: ai-docs is not a project template; run setup-project-ai-docs-claude.sh (alias: newaidocs) inside the target directory%b\n" "$RED" "$NC"
  exit 1
fi

# Check for copier
if ! command -v copier >/dev/null 2>&1; then
  echo -e "${RED}Error: copier is not installed${NC}"
  echo "Install with: pip install copier"
  exit 1
fi

# Create target directory if it doesn't exist
if [ "$TARGET_DIR" != "." ] && [ ! -d "$TARGET_DIR" ]; then
  mkdir -p "$TARGET_DIR"
fi

# Determine project name from target directory
# We need to cd into the target directory to get its absolute path and basename
ORIGINAL_DIR="$(pwd)"
cd "$TARGET_DIR"
TARGET_ABS_PATH="$(pwd)"
PROJECT_NAME=$(basename "$TARGET_ABS_PATH")
cd "$ORIGINAL_DIR"

# Derive a language-appropriate package identifier from the project name.
PACKAGE_NAME=$(printf "%s" "$PROJECT_NAME" | tr '-' '_')
case "$TEMPLATE_NAME" in
  java-cli-base|kotlin-cli-base|scala-cli-base|clojure-cli-base)
    PACKAGE_SLUG=$(printf "%s" "$PROJECT_NAME" | tr '[:upper:]' '[:lower:]' | tr -cd '[:alnum:]')
    if [ -z "$PACKAGE_SLUG" ]; then
      printf "${RED}Error: unable to derive JVM package name from project name: %s${NC}\n" "$PROJECT_NAME"
      exit 1
    fi
    PACKAGE_NAME="com.example.$PACKAGE_SLUG"
    ;;
  switftmac)
    PACKAGE_SLUG=$(printf "%s" "$PROJECT_NAME" | tr '[:upper:]' '[:lower:]' | tr -cd '[:alnum:]')
    if [ -z "$PACKAGE_SLUG" ]; then
      printf "${RED}Error: unable to derive bundle identifier from project name: %s${NC}\n" "$PROJECT_NAME"
      exit 1
    fi
    BUNDLE_IDENTIFIER="com.example.$PACKAGE_SLUG"
    ;;
esac

case "$TEMPLATE_NAME" in
  python-cli-base)
    PROJECT_DESCRIPTION="A Python CLI application"
    ;;
  python-colab-base)
    PROJECT_DESCRIPTION="A Python and Google Colab project"
    ;;
  java-cli-base)
    PROJECT_DESCRIPTION="A Java CLI application"
    ;;
  go-cli-base)
    PROJECT_DESCRIPTION="A Go CLI application"
    ;;
  elixir-otp-base)
    PROJECT_DESCRIPTION="An Elixir OTP application"
    ;;
  cpp-cli-base)
    PROJECT_DESCRIPTION="A C++ CLI application"
    ;;
  cpp-3dgame-base)
    PROJECT_DESCRIPTION="A C++ 3D game application"
    ;;
  godot-cpp-3dgame-base)
    PROJECT_DESCRIPTION="A Godot 3D game with a C++ GDExtension"
    ;;
  unreal-cpp-3dgame-base)
    PROJECT_DESCRIPTION="An Unreal Engine 5.9.0 rotating cube with first-person controls"
    ;;
  raspberry-pi-cpp-base)
    PROJECT_DESCRIPTION="A 64-bit Raspberry Pi C++ application"
    ;;
  rust-cli-base)
    PROJECT_DESCRIPTION="A Rust CLI application"
    ;;
  blood-cli-base)
    PROJECT_DESCRIPTION="A Blood CLI application"
    ;;
  mojo-cli-base)
    PROJECT_DESCRIPTION="A Mojo CLI application"
    ;;
  rattle-cli-base)
    PROJECT_DESCRIPTION="A verified Rattle CLI application"
    ;;
  kotlin-cli-base)
    PROJECT_DESCRIPTION="A Kotlin CLI application"
    ;;
  scala-cli-base)
    PROJECT_DESCRIPTION="A Scala CLI application"
    ;;
  clojure-cli-base)
    PROJECT_DESCRIPTION="A Clojure CLI application"
    ;;
  react-vite-typescript-base)
    PROJECT_DESCRIPTION="A React Vite TypeScript application"
    ;;
  mcp-server-typescript-base)
    PROJECT_DESCRIPTION="A TypeScript MCP server"
    ;;
  node-typescript-cli-base)
    PROJECT_DESCRIPTION="A Node.js TypeScript CLI application"
    ;;
  shellscripts-base)
    PROJECT_DESCRIPTION="A portable shell script project"
    ;;
  arm64-macos-cli-base)
    PROJECT_DESCRIPTION="An ARM64 macOS assembly CLI application"
    ;;
  switftmac)
    PROJECT_DESCRIPTION="A native Swift macOS application"
    ;;
  mmix-cli-base)
    PROJECT_DESCRIPTION="A portable MMIXAL CLI application"
    ;;
  *)
    printf "${RED}Error: no project description configured for template: %s${NC}\n" "$TEMPLATE_NAME"
    exit 1
    ;;
esac

if [ "$TEMPLATE_NAME" = "switftmac" ]; then
  bash "$TEMPLATE_PATH/template/scripts/check-host.sh"
fi

echo -e "${BLUE}=== Creating Project ===${NC}"
echo "Template: $TEMPLATE_NAME"
echo "Target: $TARGET_DIR"
echo "Project Name: $PROJECT_NAME"
echo "Package Name: $PACKAGE_NAME"
echo ""

# Run Copier
COPIER_EXTRA_DATA=()
if [ -n "$BUNDLE_IDENTIFIER" ]; then
  COPIER_EXTRA_DATA+=(--data "bundle_identifier=$BUNDLE_IDENTIFIER")
fi
copier copy --trust --defaults \
  --data project_name="$PROJECT_NAME" \
  --data package_name="$PACKAGE_NAME" \
  --data module_path="$PROJECT_NAME" \
  --data project_description="$PROJECT_DESCRIPTION" \
  --data python_version="3.12" \
  --data author_name="" \
  --data author_email="" \
  --data coverage_threshold=80 \
  --data jvm_target=21 \
  "${COPIER_EXTRA_DATA[@]}" \
  "$TEMPLATE_PATH" "$TARGET_DIR"

echo ""
echo -e "${GREEN}✓ Project created successfully!${NC}"
echo ""
