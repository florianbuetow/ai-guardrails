# Blood CLI Base Template

Copier template for [Blood](https://github.com/anomalyco/blood) CLI applications with full validation infrastructure.

> Blood is early pre-alpha and has no backward compatibility before 1.0. The template pins Blood **0.0.30**. A newer Blood release can refuse this pin as too old, and then a bump means `blood rewrite --to X.Y.Z` and a rerun of `just test-blood-cli-base`.

## Features

- **Blood 0.0.30**, pinned exactly with `toolchain` in `workspace.blood`
- **Hello world program** split across `cli -> application -> domain`, one Blood package per layer
- **Just task runner** for all commands
- **Pre-commit hook** that runs `just ci-quiet`
- **AGENTS.md** for AI-assisted development

### Platforms

| Platform | State |
|----------|-------|
| macOS 15+ on Apple Silicon | Generated CI and all violation tests run here |
| Linux x86-64 and arm64 | Supported by Blood; the template was not run there |
| Windows 10/11 x86-64 | Experimental in Blood; the template was not run there. Recipes run in Git Bash, and each compiler version is installed by hand |

Intel Macs are not supported by Blood.

### Validation Tools

| Tool | Purpose | Why It's Used |
|------|---------|---------------|
| **blood check** | Type checking | Types, ownership, undeclared package imports and dependency cycles |
| **blood lint** | Linting | Correctness and naming rules; warnings and advice both fail |
| **blood lint --dead** | Dead code | Finds definitions nothing reaches |
| **check-manifests.sh** | Security | Requires the compiler pin, `caps` on every package, and `caps: []` outside `cli` |
| **blood pkg fetch --frozen** | Dependency hygiene | Verifies `package.lock` against the manifests without network access |
| **semgrep** | Custom static analysis | Text-pattern rules for fallbacks, suppressions, FFI and domain purity |
| **codespell** | Spell checking | Catches typos in code, comments, and documentation |
| **ShellCheck + shfmt** | Shell scripts | Checks the project's own scripts |
| **blood test** | Testing | Unit tests, property tests with shrinking, and a run under AddressSanitizer |
| **cli_blackbox.sh** | Testing | Runs the built executable and compares its output |

Blood has no formatter, coverage tool, vulnerability scanner or meta-linter yet, so the pipeline has no such steps.

## Template Structure

```
blueprints/blood-cli-base/
├── copier.yml                          # Template configuration
├── README.md                           # This file
└── template/                           # Template files
    ├── workspace.blood                 # Members and compiler pin
    ├── package.lock
    ├── blood-lint.json
    ├── .gitattributes
    ├── .gitignore.template
    ├── .semgrepignore.template
    ├── .pre-commit-config.yaml.template
    ├── justfile.template
    ├── README.md.template
    ├── AGENTS.md.template
    ├── src/
    │   ├── cli/                        # package.blood, main.blood, main_tests.blood
    │   ├── application/                # package.blood, hello.blood, hello_tests.blood
    │   └── domain/                     # package.blood, greeting.blood, greeting_tests.blood
    ├── tests/
    │   └── cli_blackbox.sh
    ├── scripts/
    │   └── check-manifests.sh
    ├── data/
    │   ├── input/
    │   └── output/
    └── config/
        ├── semgrep/
        └── codespell/
            └── ignore.txt
```

## Usage

### Via just create

```bash
cd /path/to/ai-guardrails
just create blood-cli-base my-project
```

### Direct Copier usage

```bash
copier copy blueprints/blood-cli-base my-project
cd my-project
just init
just run
```

## Template Questions

The template will ask:

- **project_name**: Project name (e.g., my-blood-tool)
- **package_name**: Blood package and namespace root (lowercase letters, digits and `_`, e.g., my_blood_tool)
- **project_description**: Short description
- **author_name**: Author name
- **author_email**: Author email

## Semgrep Rules

Semgrep has no Blood parser, so every rule is a text pattern.

| Rule | Purpose |
|------|---------|
| `no-default-fallbacks` | Bans `??` and `.unwrap_or(...)` |
| `no-silent-error-discard` | Bans binding a `try` result to `_` or collapsing it into an `Option` |
| `no-skip-tests` | Bans `@skip` |
| `no-lint-suppression` | Bans `allow` and `affine` entries in `blood-lint.json` |
| `no-ffi` | Bans FFI declarations, `allow_ffi`, `allow_callbacks`, `@export`, `@c_fn` and `std.Unsafe` |
| `no-debug-output` | Bans `dbg(...)` |
| `domain-must-be-pure` | Bans `needs { ... }` and `provide { ... }` in `src/domain/` |
| `no-toolchain-override` | Bans `BLOOD_TOOLCHAIN` in scripts and the justfile |
| `no-shellcheck-disable` | Bans `# shellcheck disable=` |

## Requirements

- **Blood 0.0.30** - `brew install anomalyco/tap/blood` or the [official installer](https://github.com/anomalyco/blood#get-started)
- **Clang 16+** - Xcode Command Line Tools on macOS
- **just**, **copier**, **git**
- **codespell**, **semgrep**, **ShellCheck**, **shfmt**

## Testing the Template

```bash
cd /path/to/ai-guardrails
just test-blood-cli-base
```

This will:
1. Generate a test project in a temp directory
2. Run `just ci` in it, which must pass
3. Fire the generated pre-commit hook
4. Inject each case in `violations/blood-cli-base/`, run its recipe, and require both a failure and the expected diagnostic

## Sources

Based on:
- [anomalyco/blood](https://github.com/anomalyco/blood)
- ai-guardrails/blueprints/rust-cli-base
