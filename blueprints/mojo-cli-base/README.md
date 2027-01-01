# Mojo CLI Base Template

Copier template for Mojo CLI applications with validation built from the official Mojo toolchain.

## Features

- **Mojo 1.3.0**, pinned exactly and installed by uv (`uv add mojo` ships the compiler, formatter, documentation tool and sanitizer support)
- **Just task runner** for all commands
- **Pre-commit hook** running `just ci-quiet`
- **AGENTS.md** with Mojo-specific rules for AI-assisted development
- Layered starter application: `main -> cli -> application -> domain`, with unit tests, a property test and a benchmark

### Validation Tools

| Tool | Purpose | Why It's Used |
|------|---------|---------------|
| **mojo format** / **mblack --check** | Formatting | The official formatter; `mblack` is the binary behind `mojo format` and provides the read-only check mode |
| **mojo build --Werror** | Type checking | Compiler type, ownership and warning diagnostics, with every warning an error |
| **mojo doc --diagnose-missing-doc-strings** | Documentation | Compiler diagnostics for missing or partial docstrings on the public API |
| **std.testing** | Unit tests | The official test framework; each test file is a program run with `mojo run` |
| **std.testing.prop** | Property tests | The official property-testing package |
| **--sanitize=address / thread** | Runtime safety | Tests rerun under AddressSanitizer and ThreadSanitizer |
| **std.benchmark** | Benchmarks | Informational `just bench`; benchmarks are compile-checked in CI |
| **Semgrep** (generic mode) | Custom policy rules | Text-pattern rules: no defaults, no swallowed errors, no suppressions, no skipped tests, no unsafe code |
| **Gitleaks** | Secret scanning | Finds committed credentials |
| **codespell** | Spell checking | Catches typos in code, comments, and documentation |
| **ShellCheck** | Shell linting | Lints the project scripts |
| **uv lock --check** | Dependency hygiene | The locked toolchain environment matches `pyproject.toml` |
| **pip-audit** | Vulnerability scanning | Scans the toolchain environment for known vulnerabilities |
| **check-architecture.sh** | Architecture | Enforces the import direction between layers and a pure domain |

### Not Included

- **Code coverage**: Mojo's testing framework has no coverage reporting, so none is claimed.
- **`--warn-on-unstable-apis`**: it flags `print`, `range` and `len` in Mojo 1.3.0, so it cannot be a gate.
- **Third-party Mojo tools** (mutation testing, community linters): only the official toolchain is used.
- **A performance regression gate**: `just bench` compares against no baseline.

## Platforms

Mojo supports Apple Silicon macOS and Linux (x86-64 and arm64). The template was verified on Apple Silicon macOS. On macOS, AddressSanitizer needs Homebrew LLVM (`brew install llvm`) because Apple's Clang runtime rejects the AddressSanitizer ABI Mojo emits. On Linux the default toolchain runtime is used; that path is unverified.

## Usage

### Via just create

```bash
cd /path/to/ai-guardrails
just create mojo-cli-base my-project
```

### Direct Copier usage

```bash
copier copy blueprints/mojo-cli-base my-project
cd my-project
just init
just run 1 2 3
```

## Template Questions

- **project_name**: Project name (e.g., my-cli-tool)
- **package_name**: Mojo package name (e.g., my_cli_tool)
- **project_description**: Short description
- **author_name**: Author name
- **author_email**: Author email

## Semgrep Rules

| Rule | Purpose |
|------|---------|
| `no-default-values` | Bans default parameter values, `.get(key, default)` and `.or_else(default)` |
| `no-swallowed-errors` | Bans `except` blocks that only `pass` |
| `no-suppression` | Bans formatter and checker suppression comments, and compiler flags that hide diagnostics |
| `no-skip-tests` | Bans `suite.skip[...]()` and the `--skip`, `--skip-all` and `--only` test flags |
| `no-unsafe` | Bans `UnsafePointer`, `unsafe_` APIs, `external_call` and raw MLIR in `src/` |
| `no-or-true` | Bans `|| true` and similar in shell scripts and the justfile |
| `no-shellcheck-disable` | Bans `# shellcheck disable` |

## Requirements

- **uv**, **just**, **copier**, **git**
- **semgrep**, **codespell**, **gitleaks**, **shellcheck**
- A C toolchain for linking; on macOS also Homebrew LLVM

## Testing the Template

```bash
cd /path/to/ai-guardrails
just test-mojo-cli-base
```

This renders a project, runs its `just ci`, fires the pre-commit hook, checks the built CLI, then injects each overlay in `violations/mojo-cli-base/` and requires the targeted recipe to fail with the expected diagnostic.
