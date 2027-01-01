#!/bin/bash

set -e  # Exit on error

echo ""
echo "Setting up AI project template aliases..."
echo ""

# Repository configuration
REPO_URL="https://github.com/florianbuetow/ai-guardrails.git"
TEMPLATES_DIR="$HOME/scripts/ai-guardrails"
SETUP_DIR="$TEMPLATES_DIR/project-setup"

# Alias name -> setup script (one entry per template)
ALIASES=(
  "newpy:setup-project-python-cli-base-claude.sh"
  "newpycolab:setup-project-python-colab-base-claude.sh"
  "newjava:setup-project-java-cli-base-claude.sh"
  "newgo:setup-project-go-cli-base-claude.sh"
  "newcpp:setup-project-cpp-cli-base-claude.sh"
  "newgamecpp:setup-project-cpp-3dgame-base-claude.sh"
  "newgodotcpp:setup-project-godot-cpp-3dgame-base-claude.sh"
  "newunrealcpp:setup-project-unreal-cpp-3dgame-base-claude.sh"
  "newpicpp:setup-project-raspberry-pi-cpp-base-claude.sh"
  "newelixir:setup-project-elixir-otp-base-claude.sh"
  "newrust:setup-project-rust-cli-base-claude.sh"
  "newblood:setup-project-blood-cli-base-claude.sh"
  "newmojo:setup-project-mojo-cli-base-claude.sh"
  "newrattle:setup-project-rattle-cli-base-claude.sh"
  "newkotlin:setup-project-kotlin-cli-base-claude.sh"
  "newscala:setup-project-scala-cli-base-claude.sh"
  "newclojure:setup-project-clojure-cli-base-claude.sh"
  "newreact:setup-project-react-vite-typescript-base-claude.sh"
  "newmcp:setup-project-mcp-server-typescript-base-claude.sh"
  "newnode:setup-project-node-typescript-cli-base-claude.sh"
  "newshell:setup-project-shellscripts-base-claude.sh"
  "newarm64:setup-project-arm64-macos-cli-base-claude.sh"
  "newswift:setup-project-switftmac-claude.sh"
  "newmmix:setup-project-mmix-cli-base-claude.sh"
  "newaidocs:setup-project-ai-docs-claude.sh"
  "newaireview:setup-project-ai-review-claude.sh"
)
UPDATE_ALIAS="alias update-templates='cd ~/scripts/ai-guardrails && git pull && cd - > /dev/null'"

# Create ~/scripts directory if it doesn't exist
echo "Creating ~/scripts directory..."
mkdir -p ~/scripts
echo "✓ Directory created/verified: ~/scripts"
echo ""

# Clone or update the repository
if [ -d "$TEMPLATES_DIR/.git" ]; then
  echo "Updating existing ai-guardrails repository..."
  cd "$TEMPLATES_DIR"
  git pull --quiet
  echo "✓ Repository updated"
  echo ""
else
  echo "Cloning ai-guardrails repository to ~/scripts/ai-guardrails..."
  git clone --quiet "$REPO_URL" "$TEMPLATES_DIR"
  echo "✓ Repository cloned"
  echo ""
fi

# Verify every setup script exists, then make it executable
for entry in "${ALIASES[@]}"; do
  script_name="${entry#*:}"
  script_path="$SETUP_DIR/$script_name"
  if [ ! -f "$script_path" ]; then
    echo "✗ Error: $script_name not found in cloned repository"
    exit 1
  fi
  chmod +x "$script_path"
done

# Detect the user's shell
USER_SHELL=$(basename "$SHELL")
echo "Detected shell: $USER_SHELL"
echo ""

# Determine the correct RC file based on shell
RC_FILE=""
case "$USER_SHELL" in
  zsh)
    RC_FILE="$HOME/.zshrc"
    ;;
  bash)
    # Prefer .bashrc, fall back to .bash_profile
    if [ -f "$HOME/.bashrc" ]; then
      RC_FILE="$HOME/.bashrc"
    else
      RC_FILE="$HOME/.bash_profile"
    fi
    ;;
  fish)
    RC_FILE="$HOME/.config/fish/config.fish"
    ;;
  *)
    echo "✗ Unsupported shell: $USER_SHELL"
    echo "Please manually add the following aliases to your shell configuration:"
    echo ""
    for entry in "${ALIASES[@]}"; do
      alias_name="${entry%%:*}"
      script_name="${entry#*:}"
      echo "alias $alias_name='~/scripts/ai-guardrails/project-setup/$script_name'"
    done
    echo "$UPDATE_ALIAS"
    echo ""
    exit 1
    ;;
esac

echo "Using RC file: $RC_FILE"
echo ""

# Collect the aliases that are not already present in the RC file
missing=()
for entry in "${ALIASES[@]}"; do
  alias_name="${entry%%:*}"
  if grep -q "alias $alias_name=" "$RC_FILE" 2>/dev/null; then
    echo "⚠ Alias '$alias_name' already exists in $RC_FILE — skipping"
  else
    missing+=("$entry")
  fi
done

need_update_alias=true
if grep -q "alias update-templates=" "$RC_FILE" 2>/dev/null; then
  echo "⚠ Alias 'update-templates' already exists in $RC_FILE — skipping"
  need_update_alias=false
fi

if [ ${#missing[@]} -eq 0 ] && [ "$need_update_alias" = false ]; then
  echo ""
  echo "✓ All aliases already present — nothing to add."
else
  # Ensure the file ends with a newline before appending
  if [ -f "$RC_FILE" ] && [ -n "$(tail -c 1 "$RC_FILE")" ]; then
    echo "" >> "$RC_FILE"
  fi
  echo "# Aliases for AI project templates" >> "$RC_FILE"
  for entry in ${missing[@]+"${missing[@]}"}; do
    alias_name="${entry%%:*}"
    script_name="${entry#*:}"
    echo "alias $alias_name='~/scripts/ai-guardrails/project-setup/$script_name'" >> "$RC_FILE"
    echo "✓ Added alias '$alias_name'"
  done
  if [ "$need_update_alias" = true ]; then
    echo "$UPDATE_ALIAS" >> "$RC_FILE"
    echo "✓ Added alias 'update-templates'"
  fi
  echo ""
fi

echo "================================================"
echo "Setup complete!"
echo "================================================"
echo ""
echo "To start using the aliases:"
echo ""
echo "  1. Reload your shell configuration:"
echo "     source $RC_FILE"
echo ""
echo "  2. Create a new project (one alias per language):"
echo "     newpy my-project        # Python"
echo "     newjava my-project      # Java"
echo "     newgo my-project        # Go"
echo "     newcpp my-project       # C++"
echo "     newgamecpp my-project   # C++ 3D game"
printf "     newpicpp my-project     # Raspberry Pi C++\n"
echo "     newelixir my-project    # Elixir"
echo "     newrust my-project      # Rust"
echo "     newblood my-project     # Blood"
echo "     newmojo my-project      # Mojo"
echo "     newrattle my-project    # Rattle (x86-64 Linux)"
echo "     newkotlin my-project    # Kotlin"
echo "     newscala my-project     # Scala"
echo "     newclojure my-project   # Clojure"
echo "     newreact my-project     # TypeScript + React"
echo "     newmcp my-project       # TypeScript MCP server"
echo "     newnode my-project      # Node.js TypeScript CLI"
printf "     newshell my-project     # Portable shell scripts\n"
printf "     newarm64 my-project     # ARM64 macOS assembly CLI\n"
printf "     newswift my-project     # Native Swift macOS app\n"
printf "     newmmix my-project      # MMIX assembly CLI\n"
echo ""
printf "  3. Add the AI knowledge base to the project in the current directory:\n"
printf "     newaidocs               # docs/, ARCHITECTURE.md, AGENTS.md section\n"
echo ""
echo "  4. Update templates to latest version:"
echo "     update-templates"
echo ""
echo "Or simply open a new terminal window."
echo ""
