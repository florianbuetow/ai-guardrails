# AGENTS.md


This file provides guidance to AI agents and AI-assisted development tools when working with code in this repository. This includes Claude Code, Cursor IDE, GitHub Copilot, Windsurf, and any other AI coding assistants.

## Repository Overview

This repository contains Copier templates for Python, Java, Go, Elixir, C++, Godot and Unreal Engine games, Rust, Blood, Mojo, Kotlin, Scala, Clojure, TypeScript (React), Rattle, TypeScript MCP servers, Node.js TypeScript CLIs, portable shell scripts, ARM64 macOS assembly, and MMIX assembly that enforce strict validation guardrails on AI-generated code — catching antipatterns, suppressing silent defaults, and providing immediate feedback so AI agents write better, more maintainable code from the start. The language-independent `ai-docs` template adds an agent-oriented knowledge base (`docs/`, `ARCHITECTURE.md`, and an `AGENTS.md` section mapping them) to an existing project.

## Core Coding Principles

These rules apply everywhere — repo scripts, justfiles, test infrastructure, and all language templates:

1. **Fail fast — never swallow errors.** Always propagate errors and exit with code 1 immediately. No silent fallbacks, no `|| true`, no ignored return codes. Use `set -e` or `&&` chaining in shell scripts.
2. **No default values — never assume missing values.** Check for required values explicitly and exit 1 if something is missing. Default values mask underlying issues and make them hard to debug.
3. **Never suppress checks with annotations.** Fix the underlying issue instead. No `@SuppressWarnings`, `# noqa`, `# type: ignore`, `#[allow(...)]`, `NOLINT`, `// noinspection`, `NOSONAR`, `@dialyzer`, `# shellcheck disable`, or any other mechanism that silences a checker.
4. **Use `printf` for color output — never `echo`.** Some terminals won't render ANSI escape sequences with `echo`. In shell scripts and justfiles, always use `printf` for colored or formatted text output. Plain `echo ""` is acceptable only for blank-line spacing.

5. **Do not preserve backward compatibility.**
6. **Choose the simplest implementation that fully meets the current requirements.**
7. **Prefer established, well-maintained libraries over custom implementations.**

## Git Commit Guidelines

**IMPORTANT:** When creating git commits in this repository:
- NEVER include AI attribution in commit messages
- NEVER add "Generated with [AI tool name]" or similar phrases
- NEVER add "Co-Authored-By: [AI name]" or similar attribution
- NEVER run `git add -A` or `git add .` - always stage files explicitly
- Keep commit messages professional and focused on the changes made
- Commit messages should describe what changed and why, without mentioning AI assistance
- ALWAYS run `git push` after creating a commit to push changes to the remote repository
- An explicit user instruction not to commit overrides commit and push requirements only: continue authorized local edits and validation, and leave Git history untouched.

## Current Contents

- `project-setup/setup-project-python.md` - A comprehensive guide for bootstrapping Python projects using AI agents

### Violation Tests (`violations/`)

- `violations/<language>/<rule-name>/...` contains file overlays that intentionally introduce one forbidden pattern.
- Each violation case must map to an existing guardrail rule (Semgrep, Credo, or other checker) and use valid, compilable code.

**How violation testing works:**

The key principle is that we test the generated project's own CI justfile targets — the same `just code-semgrep`, `just code-security`, etc. that developers run. We're verifying that the project's built-in guardrails catch forbidden patterns, not running checks some other way.

1. **Generate** a fresh project from the template into a temp directory.
2. **Baseline** — run the project's full CI (`just ci`) on the clean project. It must pass. This confirms the template itself is valid.
3. **For each violation:**
   a. **Inject** — copy the violation's overlay files into the generated project (originals are backed up).
   b. **Expose to scanners** — established suites stage overlays for tools that require tracked files; the Scala suite deliberately scans explicit paths and performs no git staging or commits.
   c. **Run the project's targeted justfile recipe** — e.g. `just code-security`, `just code-semgrep`. The recipe name is read from a `check` file in the violation directory; if absent, defaults to `code-semgrep`.
   d. **Expect failure** — the justfile target **must exit non-zero**. If it passes, the project's guardrail failed to catch the violation and the test fails.
   e. **Restore** — put original files back and reset git state for the next test.

This is an inverted test pattern: a passing test means the project's own CI caught the bad code.

**To add a new violation test:**

1. Create a new subdirectory under the target language (for example `violations/python-cli-base/no-default-values/`).
2. Add only the files that must be overlaid onto the generated project.
3. Optionally add a `check` file containing the justfile recipe name to run (one line, e.g. `code-security`). If omitted, `code-semgrep` is used.
4. Ensure the injected code triggers the intended rule without relying on placeholder/broken syntax.

Before running a violation, confirm that its resolved recipe (`check` or the `code-semgrep` default) exists in the rendered project's justfile and exercises the intended guardrail.

### The Python CLI Template (`blueprints/python-cli-base`)

- Python 3.12+ with uv package management
- Project structure: src/, scripts/, data/
- Validation: ruff, mypy, pyright, bandit, semgrep, deptry, codespell, pip-audit, pytestarch, pytest
- Conventions: Justfile workflow, strict directory organization, no pip or python directly

### The Python Colab Template (`blueprints/python-colab-base`)

- Standalone local-first Python 3.12+ + Google Colab template with `uv` package management, Jupytext percent-format notebooks (`notebooks/*.py`), and `google-colab-cli` workflows
- Explicit runtime profiles (`config/local.toml`, `config/colab.toml`) loaded via `RUNTIME_PROFILE` — no silent Colab auto-detection or GPU-to-CPU fallback
- Validation: all `python-cli-base` checks covering `src/` and `notebooks/`, plus `just code-notebooks` (forbids raw `.ipynb` in `src/` and `notebooks/`), Semgrep rules forbidding `google.colab` imports in `src/` and hardcoded `/content/...` paths, and `pytestarch` preventing `src/` from importing `notebooks/`
- Local notebooks & Colab UI: `just notebook` (local JupyterLab) and `just colab open` (Colab web UI) share `scripts/open-browser.sh`, which detects installed Safari, Chrome, Firefox, and Edge on macOS, Linux, and Windows and prompts for browser selection
- Colab commands (`just colab-run`, `just colab <cmd>`) are grouped directly above `CI & Testing` in the generated justfile; `just ci` runs completely offline without a Google account or Colab quota

### The Java CLI Template (`blueprints/java-cli-base`)

- Java 21+ with Gradle Kotlin DSL
- Validation: Spotless, Checkstyle, Error Prone, javac -Xlint:all -Werror, SpotBugs, semgrep, codespell, Gradle Versions Plugin, ArchUnit, JUnit 5

### The Go CLI Template (`blueprints/go-cli-base`)

- Go 1.23+ with Go modules
- Project structure: cmd/, internal/, scripts/, data/
- Validation: gofumpt, go vet, staticcheck, golangci-lint, gosec, semgrep, codespell, govulncheck, go test
- Conventions: Justfile workflow, strict error handling, no init functions, no bare returns in error funcs

### The Elixir OTP Template (`blueprints/elixir-otp-base`)

- Elixir 1.17+ with Mix build tool
- Validation: mix format, Credo, Dialyxir, mix compile --warnings-as-errors, Sobelow, mix deps.unlock --check-unused, codespell, custom Credo checks, mix audit, ExUnit

### The Rust CLI Template (`blueprints/rust-cli-base`)

- Rust 2024 edition (1.85+) with Cargo
- Project structure: src/, tests/, scripts/, data/
- Validation: rustfmt, clippy (pedantic+nursery+cargo), cargo check, cargo-geiger, cargo-machete, semgrep, codespell, cargo-deny, cargo-nextest, grcov
- Conventions: Justfile workflow, anyhow+thiserror error handling, no .unwrap(), no #[allow(...)], no unsafe

### The Blood CLI Template (`blueprints/blood-cli-base`)

- Blood 0.0.30 (pre-alpha, no backward compatibility before 1.0), pinned exactly with `toolchain` in `workspace.blood`; a bump needs `blood rewrite --to X.Y.Z` and a rerun of `just test-blood-cli-base`
- Hosts: Apple Silicon macOS 15+, Linux x86-64/arm64, Windows 10/11 x86-64 (experimental in Blood; recipes run in Git Bash). Only macOS was run; Linux and Windows are unverified
- Architecture: `cli -> application -> domain`, one Blood package per layer under `src/`; `blood check` rejects undeclared upward imports and dependency cycles, and `scripts/check-manifests.sh` requires `caps` on every package and `caps: []` on `application` and `domain`
- Validation: `blood check`, `blood lint` (warnings and advice both fail, naming rules on), `blood lint --dead`, manifest policy, `blood pkg fetch --frozen`, codespell, ShellCheck, shfmt, Semgrep text-pattern rules (Semgrep has no Blood parser), `blood test`, `blood test --asan`, and a black-box test of the built executable
- Semgrep rules: no `??`/`.unwrap_or` fallbacks, no discarded `try` results, no `@skip`, no `allow`/`affine` in `blood-lint.json`, no FFI or `std.Unsafe`, no `dbg(...)`, no `needs`/`provide` in the domain package, no `BLOOD_TOOLCHAIN` override, no `# shellcheck disable`
- No formatting, coverage, vulnerability-scan or meta-linter step: Blood has no tool for any of them, so none is faked
- `tests/languages/blood-cli-base.sh` requires the expected diagnostic for every violation, so a violation that fails for an incidental reason fails the suite

### The Mojo CLI Template (`blueprints/mojo-cli-base`)

- Mojo 1.3.0, pinned exactly in `pyproject.toml` and installed by uv (`uv sync` brings the compiler, `mblack` formatter, `mojo doc` and sanitizer support); no Python package is built
- Official toolchain only: no third-party Mojo linters or mutation-testing tools
- Architecture: `main -> cli -> application -> domain` inside one package under `src/`; `scripts/check-architecture.sh` rejects upward imports, relative imports, modules outside a layer, and input/output imports in the domain
- Validation: `mojo format`, `mblack --check`, `mojo build --Werror`, `mojo doc --Werror --diagnose-missing-doc-strings`, Gitleaks, `uv lock --check`, codespell, ShellCheck, Semgrep generic-mode rules (Semgrep has no Mojo parser), pip-audit, `std.testing` and `std.testing.prop` tests run per file by `scripts/run-tests.sh`, and the same tests under `--sanitize=address` and `--sanitize=thread`
- `scripts/run-tests.sh` fails a test file that runs no tests or skips one; `just bench` runs `std.benchmark` benchmarks, is informational and stays outside `ci`, while `code-typecheck` keeps the benchmarks compiling
- Semgrep rules: no default parameter values, `.get(key, default)` or `.or_else(default)`, no `except: pass`, no checker, formatter or compiler-diagnostic suppression, no `suite.skip[...]()` or `--skip`/`--only` flags, no `UnsafePointer`/`unsafe_`/`external_call`/MLIR in `src/`, no `|| true`, no `# shellcheck disable`
- No coverage (Mojo's testing framework reports none), no `--warn-on-unstable-apis` gate (it flags `print`, `range` and `len` in 1.3.0), and no performance regression gate: none is faked
- On macOS, AddressSanitizer links Homebrew LLVM's runtime (`scripts/asan-runtime.sh`) because Apple's Clang runtime rejects the ABI Mojo emits. Only Apple Silicon macOS was run; Linux is unverified
- `tests/languages/mojo-cli-base.sh` requires the expected diagnostic for every violation and fails a violation that declares none. The runner's `git clean` removes the untracked `uv.lock` between violations, so lockfile violations overlay their own `uv.lock`

### The Rattle CLI Template (`blueprints/rattle-cli-base`)

- [Rattle](https://github.com/anthropics/rattle) (research preview) on x86-64 Linux with AVX2: a Bazel module built against a pinned Rattle commit cloned into `vendor/rattle` and bootstrapped by `just init` (four to six hours, 32 GiB); on Apple Silicon macOS, `just vm-ci` runs the pipeline in an x86-64 container of a Colima VM through Rosetta
- Project structure: lib/ (verified plain-Rattle library with src/, specs/, proofs/), app/ (Rust-dialect CLI), tests/, scripts/, config/, data/
- Starter contract and proof are taken from Rattle's own proved test crate (`tests/programs/separate/a`)
- Validation: Rattle formatter, type check without proofs, Semgrep code rules ported from the Rust template, security rules (no FFI, inline assembly or `--unproved` builds), codespell, proof-integrity rules (no `proved = False`, `unproved`, `axioms`, `proves_on_build = False`, AnTT `axiom` or `?` holes, `#[rattlefmt::skip]`), pinned toolchain audit, `proof-check` (every crate, its tests and the executable proved), `#[test]` runs and a CLI black-box test
- No coverage or dependency-hygiene step: Rattle has neither tool nor package registry, so neither is faked
- `just test-rattle-cli-base-contracts` (`tests/test_rattle.py`) renders the template and runs the static guardrails and their violations on any host; `just test-rattle-cli-base` runs the full baseline and every violation on x86-64 Linux, and `test-create` runs only the static guardrails elsewhere

### The C++ CLI Template (`blueprints/cpp-cli-base`)

- C++23 with CMake build system
- Project structure: src/, include/, tests/, scripts/, data/
- Validation: clang-format, clang-tidy, cppcheck, flawfinder, IWYU, semgrep, codespell, GoogleTest, ASan/UBSan, lcov coverage
- Conventions: Justfile workflow, CMakePresets.json, strict compiler warnings (-Wall -Wextra -Wpedantic -Werror)

### The C++ 3D Game Template (`blueprints/cpp-3dgame-base`)

- C++23 (or C++20) with CMake + Ninja and Conan 2 dependency management
- Project structure: src/, include/, tests/ (incl. tests/deps/ smoke tests), scripts/, data/
- Full 3D-game library stack via Conan with exact pins: SDL3, Vulkan (headers/loader/volk/vk-bootstrap/VMA; MoltenVK via brew on macOS), SPIRV-Tools/-Cross, GLM, EnTT, Jolt Physics, Recast/Detour, GameNetworkingSockets, bitsery, Opus, miniaudio, tinygltf, meshoptimizer, KTX, ozz-animation, MikkTSpace, Dear ImGui (docking), ImGuizmo, RmlUi, spdlog, fmt, Tracy, SQLite3, libpqxx, zstd, xxHash, GoogleTest
- Shaders are HLSL only, compiled to SPIR-V at build time by DXC; toktx/ktx, gltfpack, and DXC (Linux) are pinned prerequisite installs via just init
- One headless-safe GoogleTest smoke test per library in tests/deps/
- Interactive Vulkan cube demo (src/demo/, `just demo`) with mouse control, ImGui menu, debug-build validation layers (fail-fast), Tracy frame profiling, and a persisted pipeline cache
- Headless GPU rendering test (`just test-render`, in ci): offscreen render + pixel readback; Linux verification via `just test-cpp-3dgame-base-linux` (amd64 Docker container with lavapipe)
- Validation: clang-format, clang-tidy, cppcheck, flawfinder, Infer, IWYU, semgrep, codespell, GoogleTest, ASan/UBSan, lcov coverage
- Conventions: Justfile workflow, CMakePresets.json (Conan toolchains), strict compiler warnings, LLVM/Clang only

### The Godot C++ 3D Game Template (`blueprints/godot-cpp-3dgame-base`)

- Native Godot 4 project with a C++ GDExtension, pinned Godot and godot-cpp, and CMake/Ninja builds on macOS, Linux, and Windows
- Open `game/project.godot` in the Godot editor. Use `just init` to prepare the toolchain and `just ci` to validate the generated project
- `just test-godot-cpp-3dgame-base` runs the generated baseline and requires the expected diagnostic from each violation. `just test-godot-cpp-contracts` renders and checks the project and fixture layout without a game build

### The Unreal Engine C++ 3D Game Template (`blueprints/unreal-cpp-3dgame-base`)

- The generated project uses Unreal Engine 5.9.0, native game and editor targets and a CubeRuntime module. A separately installed engine is required. Set `UE_ROOT` to the directory containing `Engine/` for an explicit selection.
- Run `just init` before `just run` or `just editor`. Initialization provisions the editable rotating cube level. Preserve authored content and track binary Unreal assets with Git LFS.
- `just test-unreal-cpp-contracts` checks Copier output and violation fixtures without Unreal. `just test-unreal-cpp-3dgame-base` requires a real engine, runs generated CI, then verifies each expected violation diagnostic. Godot and Unreal use `tests/game_violations.py` to inject and restore overlays.

### The Raspberry Pi C++ Template (`blueprints/raspberry-pi-cpp-base`)

- C++20 Linux userspace application targeting 64-bit Raspberry Pi OS on AArch64
- Develops natively on a Raspberry Pi or in the generated Debian Trixie `linux/arm64` Docker environment on Apple Silicon
- Architecture: `cli -> application -> domain`; Raspberry Pi hardware and NEON implementations stay behind ordinary C++ interfaces
- Validation: GCC and Clang debug/release builds, clang-format, clang-tidy with include-cleaner, cppcheck, Flawfinder, Semgrep, Gitleaks, codespell, ShellCheck, shfmt, ASan/UBSan, GoogleTest, coverage, ELF hardening checks, CLI black-box tests, and installed-artifact tests
- The starter is a small `Hello, world!` application. Performance checks require real Raspberry Pi hardware and remain outside ordinary CI
- Repository tests use `tests/test_raspberry_pi_cpp.py` to render the template, run its CI in Linux ARM64 Docker, execute the runtime image, and inject targeted violation overlays

### The Kotlin CLI Template (`blueprints/kotlin-cli-base`)

- Kotlin 2.1+ on the JVM (toolchain 21+) with Gradle Kotlin DSL
- Project structure: src/main/kotlin/, src/test/kotlin/, scripts/, data/
- Validation: ktlint, detekt, kotlinc allWarningsAsErrors, semgrep, codespell, dependency-analysis, Gradle Versions Plugin, Konsist, JUnit 5, Kover
- Conventions: Justfile workflow, `./gradlew` exclusively, no `@Suppress`, no silent fallbacks, strict compiler warnings as errors

### The Scala CLI Template (`blueprints/scala-cli-base`)

- Scala 3.3 LTS on the JVM (toolchain 21) with a pinned sbt 1.13 launcher
- Architecture: `cli -> application -> domain`, enforced with ArchUnit/MUnit dependency and cycle tests
- Custom analysis: built-in Scalafix plus a project-local semantic rule tested with scalafix-testkit
- Validation: Scalafmt, Scalafix, strict scalac warnings, WartRemover, Find Security Bugs, Semgrep, sbt-explicit-dependencies, dependency locking, codespell, sbt-updates, MUnit, ArchUnit, and scoverage
- Conventions: use `./sbtw` exclusively, no check suppressions, no silent fallbacks, statement and branch coverage enforced in `just ci`

### The Clojure CLI Template (`blueprints/clojure-cli-base`)

- Clojure 1.12+ on the JVM (toolchain 21+) with Clojure CLI, `deps.edn`, and tools.build
- Architecture: `cli -> application -> domain`, enforced with clj-depend layer rules
- Validation: cljfmt, clj-kondo, project-aware clojure-lsp diagnostics and custom linters, Eastwood, Malli runtime contracts, test.check generative checks, clj-holmes, Semgrep, unused-deps, antq, codespell, Kaocha, and kaocha-cloverage
- Conventions: explicit boundary validation, Malli contracts, pure domain functions, no checker suppressions, no silent fallbacks, no `core.typed` by default

### The React Vite TypeScript Template (`blueprints/react-vite-typescript-base`)

- React + Vite + TypeScript, Node 22+/24+, npm-only tooling
- Two-phase generation: Copier provisions guardrails, then a post-task runs `npm create vite` and merges the scaffold into the project root (nothing frozen — current scaffold and tool versions at every apply; network required)
- Project structure: src/, e2e/, scripts/, data/, config/
- Validation: prettier, oxlint (react-hooks, jsx-a11y, correctness rules), tsc, semgrep, codespell, oxlint security pass (no-eval + correctness), knip, dependency-cruiser, vitest + Testing Library, Playwright, npm audit
- Conventions: Justfile workflow, npm/npx exclusively, no eslint-disable/oxlint-disable, no @ts-ignore, no skipped tests

### The TypeScript MCP Server Template (`blueprints/mcp-server-typescript-base`)

- TypeScript MCP SDK v2, Node 22.19+, ES modules, npm-only tooling, stdio transport
- Architecture: `index.ts` → `server.ts` → `tools/*` → `services/*`; business services never depend on MCP adapters
- Validation: prettier, oxlint, tsc, semgrep, codespell, knip, dependency-cruiser, Vitest, real MCP client integration tests, npm audit
- MCP guardrails: stdout is reserved for JSON-RPC, tool inputs have no silent defaults, recoverable failures return model-readable tool errors

### The Node.js TypeScript CLI Template (`blueprints/node-typescript-cli-base`)

- TypeScript on Node.js 24+, ES modules, npm-only tooling, executable `bin` plus a typed public API under `exports`
- Architecture: `index.ts -> cli/* -> application/* -> domain/*`, enforced by dependency-cruiser (import direction) and `@nielspeter/ts-archunit` (function-body rules behind `just code-architecture-deep`)
- Everything runs locally from the repository: no containers, SaaS, databases, external APIs, hosted analysis, or live vulnerability feeds (no `npm audit`)
- Validation: prettier, oxlint, tsc, semgrep, codespell, ShellCheck + shfmt, knip, dependency-cruiser, ts-archunit, CodeQL CLI, Gitleaks, publint, `@arethetypeswrong/cli`, `npm pack --dry-run`, Vitest (unit, fast-check property, `expectTypeOf` type, `child_process` CLI black-box, and packed-artifact tests), V8 coverage thresholds, StrykerJS mutation thresholds
- CLI guardrails: exit `0`/`1`/`2` for success/runtime failure/usage error, stdout reserved for results, no shell execution (`exec`, `execSync`, `shell: true` forbidden), no argv or env fallbacks

### The Portable Shell Scripts Template (`blueprints/shellscripts-base`)

- POSIX shell source with macOS and Linux compatibility checks
- Project structure: src/, test/, scripts/, data/, config/
- Validation: shfmt, ShellCheck, Bash/dash/BusyBox ash/ksh/zsh syntax checks, checkbashisms, Semgrep, codespell, executable `test/test*.sh` tests, Bats, ShellSpec, and kcov coverage
- Conventions: Justfile workflow, executable project scripts, no checker suppressions, no silent fallbacks

### The ARM64 macOS Assembly CLI Template (`blueprints/arm64-macos-cli-base`)

- 100% hand-written ARM64 assembly (`.S`, preprocessed) for Apple Silicon macOS; no C or C++ anywhere
- Clang acts only as assembler and linker driver; the binary links `libSystem` through the standard dynamic linker and issues **no raw syscalls** — `svc` is forbidden everywhere with no exemption directory
- Build target fixed at `arm64-apple-macos11` (the first Apple Silicon release) with generic `arm64` tuning; no `-mcpu` question
- Architecture: `main.S -> lib/*`, with `lib/io.S` as the sole libSystem boundary. `just code-architecture` proves this from object files: `external(obj) = undefined(obj) - project_defined` must be empty for every object except `io.o`
- ABI discipline is carried by `FUNC`/`ENDFUNC` and `FRAME_PUSH`/`FRAME_POP` macros, which guarantee 16-byte alignment and balanced frames. `just code-abi` enforces the discipline rather than claiming to prove ABI correctness
- Validation: conservative hygiene formatter, mechanical ARM64 style policy, codespell, ShellCheck + shfmt, Semgrep generic policy rules, Clang integrated-assembler validation with `-Wa,--fatal-warnings`, exact-equality import and dylib allowlists, `codesign` verification, Mach-O structure checks, assembly unit executables, CLI black-box tests, and FileCheck assertions over real disassembly
- **No coverage and no mutation testing**: neither has a workable equivalent for hand-written assembly, so neither is faked
- Requires Homebrew LLVM (keg-only) for `FileCheck`, `llvm-objdump`, `llvm-readobj` and `llvm-mca`; `scripts/llvm-bin.sh` resolves it or fails
- `just perf-mca` prints an `llvm-mca` throughput report — informational, deliberately outside `ci`. ArmLS and `xctrace` are documented as developer-only tools and are never CI gates
- `code-lspchecks` here means Clang's integrated assembler, **not** ArmLS; the generated AGENTS.md says so explicitly

### The Swift macOS Application Template (`blueprints/switftmac`)

- Native Swift 6.4 SwiftUI/AppKit desktop application targeting macOS Tahoe 26.0; development requires Apple Silicon, macOS 26.6+, and Xcode 27 build 27A266a
- CLI-only workflow using XcodeGen and `xcodebuild`; generated scheme `App` builds a conventional signed `.app` bundle and `just run` launches it
- Architecture: `App -> UI -> Application -> Domain`, with Infrastructure implementing application-facing interfaces; dependency and import direction are checked
- Validation: `swift format`, SwiftLint and analyzer rules, SwiftSyntax policy checks, Semgrep, Gitleaks, OSV-Scanner, ShellCheck, shfmt, codespell, DocC, bundle/signature inspection, and dependency locks
- Tests: Swift Testing, XCTest/XCUIAutomation, accessibility audits, SnapshotTesting, ViewInspector, PropertyBased, coverage thresholds, AddressSanitizer, ThreadSanitizer, Main Thread Checker, and performance measurements
- `just init` installs and configures the complete pinned toolchain after a separate host preflight and creates the initial runner-bound performance baseline when absent; CI never refreshes that baseline, and `just performance-baseline` is the explicit recalibration path
- Missing or wrong tool versions, missing performance baselines, runner identity changes, skipped/empty tests, and performance regressions fail instead of being skipped

### The MMIX Assembly CLI Template (`blueprints/mmix-cli-base`)

- MMIX assembly (`.mms`) with pinned generated MMIXware C sources vendored into every generated project
- Builds `mmixal`, `mmix`, `mmotype`, and the local C guardrail executable using the host C compiler
- Validation is fully local and offline: no Semgrep, Gitleaks, codespell, containers, external rule packs, hosted APIs, or downloaded data
- Guardrails cover lexical/style policy, `Main`, instructions, `$255`, `LOC`/`GREG`/`IS`/`TRAP`, register names, magic addresses, the main/parse/format/io source boundaries, and generated/untracked artifacts
- Tests parse assembler warnings and `.mml` listings, inspect `.mmo` objects with `mmotype`, run black-box and machine-state assertions with `mmix`, and calculate instruction coverage from `mmix -P` profiles
- Generated-project prerequisites are Git, `just`, and a C compiler (GCC/Clang on Unix, MSVC on Windows); Copier is needed only to render the blueprint
- One C `mmix-guard` driver owns validation, declarative tests, exact capability allowlists, vendor hashing, and coverage (80% minimum); generated validation never downloads dependencies

### The AI Review Template (`blueprints/ai-review`)

- Language-independent additive Bash installer (`newaireview`); no Python/uv runtime
- Preserves existing justfile/README, installs recipes and README license notices;
  refuses conflicts and unsafe paths, rolls back failure
- `just ci-ai` prints help; `ci-ai-{claude,codex,grok}` takes scope
  `diff|commit|global`, a required agent (`all` runs every enabled reviewer) and optional
  commit hash (commit defaults HEAD); missing or invalid arguments print short help and a next step
- JSON configuration registers parallel reviewers and models; independent verifier
  sessions assess findings before final severity gating
- Reviewer prompts expand `{{BASENAME}}` Markdown includes; shared fragments define
  read-only investigation, report writing and low/medium/high severity
- Agents must not change project files; they write only their assigned timestamped
  Markdown report under `~/reports/ai-review/`
- High requires a documented project-intent/goal contradiction and fails CI after
  verification; medium/low are reported; incomplete sessions always fail
- Specs review establishes project intent, finds documentation contradictions/gaps,
  and correlates documentation with implementation; coverage review reads reports
- `just test-ai-review` runs Bash installer and simulated CLI tests; live CLI/model
  authentication and permissions require deployment verification

### The AI Docs Template (`blueprints/ai-docs`)

- Language-independent knowledge base following the layout in OpenAI's harness engineering article; adds files to the current directory instead of creating a project
- Installed by `project-setup/setup-project-ai-docs-claude.sh` (alias `newaidocs`), which takes no arguments; `just create ai-docs` is rejected
- Renders `template/` into the current directory: `docs/` plus a root `ARCHITECTURE.md`, which maps the project's code only
- `docs/README.md` explains the layout, its principles, and the workflow, derived from the article
- Installs the doc-gardening skill in `.agents/skills/doc-gardening/SKILL.md` (where Codex discovers skills) plus a pointer in `.claude/skills/doc-gardening/SKILL.md` (where Claude Code discovers them); the installed docs tell agents to remind the user to run it and to offer running it in a subagent. The repository `.gitignore` re-includes `blueprints/ai-docs/template/.claude/`, which its `.claude/` rule would otherwise hide
- Appends `agents-section.md` to `AGENTS.md` (creating it if missing): the section maps every folder and file with its purpose and when to read or update it
- Exits 1 without changing anything when `docs`, `ARCHITECTURE.md`, or either skill directory exists, when a `CLAUDE.md` exists (agent instructions belong in a real `AGENTS.md` only), when `AGENTS.md` is a symlink, not a regular file, or not writable, when `.agents`, `.claude`, or their `skills` directories are symlinks or not directories, or when the directory is not writable; if rendering or the `AGENTS.md` update fails, it removes exactly the paths it created and restores `AGENTS.md`
- After installing, when git is installed and the directory is inside a git work tree, runs `git check-ignore` on every file in `docs/`, on `ARCHITECTURE.md`, and on both skill files; if git ignores any, it prints a warning (all of `docs/`, or the ignored files) with the matching ignore rules and exits 1. Git failures other than "not a git repository" exit 1 instead of skipping the check
- Tested by `just test-ai-docs` (`tests/test_ai_docs.py`), which also pins the layout and checks that the `AGENTS.md` section and `docs/README.md` cover every installed path; `just test-create` skips it because it has no project CI

All project templates emphasize creating immediately runnable projects with no placeholders, comprehensive CI pipelines, and AGENTS.md files for AI agent guidance. `ai-docs` is the exception: it installs documentation skeletons whose HTML comments tell the project what to fill in.

After changing a template, render a fresh project and inspect generated paths for duplicate trees, empty leftover directories, and unrendered template syntax before broader validation.

## Justfile Conventions

These rules apply to all justfiles — in this repository and in all generated templates:

1. **Use `printf` for colored or formatted output** — never `echo` with ANSI escape sequences, as some terminals won't render colors with `echo`. Plain `echo ""` is acceptable only for blank-line spacing.
2. **Add an empty `@echo ""` line before and after each target's command block** to visually separate output between targets.
3. **The `help` target must be a dedicated recipe** with manually written `printf` lines that group related commands and order them by typical execution flow (setup → run → code quality → testing). Never use `just --list` for help output.
4. **The default target (`_default`) must call `just help`.**
5. **Every target must end with a clear status message**: green (`\033[32m`) on success, red (`\033[31m`) on failure with `exit 1`.
6. **Composite targets (e.g. `ci`) must fail fast**: use `set -e` or `&&` chaining to ensure immediate abort on the first error.

## Repository Commands

- `just ci` — Run all repo-level checks (codespell, semgrep, shellcheck) + all template tests
- `just test` — Run baseline + violation tests for all templates
- `just test-<language>` — Run tests for one template family (python-cli-base, python-colab-base, java-cli-base, go-cli-base, elixir-otp-base, cpp-cli-base, cpp-3dgame-base, godot-cpp-3dgame-base, unreal-cpp-3dgame-base, raspberry-pi-cpp-base, rust-cli-base, blood-cli-base, mojo-cli-base, rattle-cli-base, kotlin-cli-base, scala-cli-base, clojure-cli-base, react-vite-typescript-base, mcp-server-typescript-base, node-typescript-cli-base, shellscripts-base, arm64-macos-cli-base, switftmac, mmix-cli-base, ai-docs)
- `just check` — Verify required tools are installed
- `just create <template> <target-dir>` — Scaffold a new project from a blueprint

Before concluding, verify and report evidence for every language, component, and comparison explicitly named in the user's request.

## Delegating to Sub-Agents

For large implementation tasks, long debugging sessions, or any work that benefits from a dedicated executor, read and follow [DELEGATE.md](DELEGATE.md). It covers how to spin up an isolated Codex sub-agent in a fresh tmux session, send it instructions, monitor its progress, and tear down the session when done. Use delegation whenever a task is substantial enough that running it in a separate agent avoids polluting your main context.

## Landing the Plane (Session Completion)

**When ending a work session**, you MUST complete ALL steps below. Work is NOT complete until `git push` succeeds.

For implementation requests, diagnosis, research, review, or partial validation is not completion. Continue through the requested edits and applicable quality gates; if a gate cannot run, report the exact blocker and do not claim completion.

**MANDATORY WORKFLOW:**

1. **File issues for remaining work** - Create issues for anything that needs follow-up
2. **Run quality gates** (if code changed) - Tests, linters, builds
3. **Update issue status** - Close finished work, update in-progress items
4. **PUSH TO REMOTE** - This is MANDATORY:
   ```bash
   git pull --rebase
   git push
   git status  # MUST show "up to date with origin"
   ```
5. **Clean up** - Clear stashes, prune remote branches
6. **Verify** - All changes committed AND pushed
7. **Hand off** - Provide context for next session

**CRITICAL RULES:**
- Work is NOT complete until `git push` succeeds
- NEVER stop before pushing - that leaves work stranded locally
- NEVER say "ready to push when you are" - YOU must push
- If push fails, resolve and retry until it succeeds
