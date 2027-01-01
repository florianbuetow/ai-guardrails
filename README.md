# AI Guardrails: Project Templates with Automatic Checks for Guiding Autonomous Coding Agents

![Made with AI](https://img.shields.io/badge/Made%20with-AI-333333?labelColor=f00) ![Verified by Humans](https://img.shields.io/badge/Verified%20by-Humans-333333?labelColor=brightgreen)

Copier templates for Python, Java, Go, Elixir, C++, Vulkan, Godot and Unreal Engine 3D games, Rust, Blood, Mojo, Rattle, Kotlin, Scala, Clojure, React/Vite/TypeScript, TypeScript MCP servers, Node.js TypeScript CLIs, portable shell scripts, ARM64 macOS assembly, native Swift macOS applications, and MMIX assembly that enforce strict validation guardrails on AI-generated code — catching antipatterns, suppressing silent defaults, and providing immediate feedback so AI agents write better, more maintainable code from the start.

## Quick Start

**Python CLI:**

```bash
copier copy https://github.com/florianbuetow/ai-guardrails/blueprints/python-cli-base my-project
cd my-project
just init
just run
```

**Java CLI:**

```bash
copier copy https://github.com/florianbuetow/ai-guardrails/blueprints/java-cli-base my-java-project
cd my-java-project
just init
just run
```

**Go CLI:**

```bash
copier copy https://github.com/florianbuetow/ai-guardrails/blueprints/go-cli-base my-go-project
cd my-go-project
just init
just run
```

**Elixir OTP:**

```bash
copier copy https://github.com/florianbuetow/ai-guardrails/blueprints/elixir-otp-base my-elixir-project
cd my-elixir-project
just init
just run
```

**C++ CLI:**

```bash
copier copy https://github.com/florianbuetow/ai-guardrails/blueprints/cpp-cli-base my-cpp-project
cd my-cpp-project
just init
just run
```

**Vulkan 3D Game (C++)**

```bash
copier copy https://github.com/florianbuetow/ai-guardrails/blueprints/cpp-3dgame-base my-cpp-3dgame-project
cd my-cpp-3dgame-project
just init
just run
```

**Godot 4.8 3D Game (C++23)**

Start from the root of this repository after installing the [desktop prerequisites](blueprints/godot-cpp-3dgame-base/template/README.md.template).

```bash
just create godot-cpp-3dgame-base my-game
cd my-game
just init
just run
```

**Run `just init` before opening the editor.** It downloads the pinned tools, builds the native extension and registers it before the first import. This avoids a Godot 4.8 shutdown crash observed on Apple Silicon. The export archive alone is 1.35 GB.

Collect six glowing samples in Signal Garden. Move with WASD, look with the mouse and jump with Space. After closing the game, use `just editor` to edit the scene, `just ci` to validate it or `just export-release` to package it for the host OS.

**Unreal Engine 5.9.0 rotating cube (C++)**

Install Unreal Engine 5.9.0 separately and prepare the [desktop prerequisites](blueprints/unreal-cpp-3dgame-base/template/README.md.template). Set `UE_ROOT` to the installation directory containing `Engine/` to select an explicit installation.

```bash
just create unreal-cpp-3dgame-base my-game
cd my-game
just init
just run
```

Move with WASD, look with the mouse, jump with Space, pause with P and restart with R. Open the editable cube level with `just editor`. Use `just doctor` to check prerequisites, `just ci-fast` during development and `just ci` for full validation. On macOS, initialization can download the Metal Toolchain for the selected Xcode. Keep the resulting map under Git LFS.

**Raspberry Pi C++:**

```bash
just create raspberry-pi-cpp-base my-pi-project
cd my-pi-project
just container-init
just container-run
```

This template targets 64-bit Raspberry Pi OS and supports development from
Apple Silicon through its Debian Trixie `linux/arm64` container. Hardware
behavior and performance measurements still run on the Raspberry Pi.

**Rust CLI:**

```bash
copier copy https://github.com/florianbuetow/ai-guardrails/blueprints/rust-cli-base my-rust-project
cd my-rust-project
just init
just run
```

**Blood CLI:**

```bash
copier copy https://github.com/florianbuetow/ai-guardrails/blueprints/blood-cli-base my-blood-project
cd my-blood-project
just init
just run
```

**Mojo CLI:**

```bash
copier copy https://github.com/florianbuetow/ai-guardrails/blueprints/mojo-cli-base my-mojo-project
cd my-mojo-project
just init
just run 1 2 3
```

**Rattle CLI** (x86-64 Linux with AVX2; `just init` bootstraps the pinned Rattle toolchain, which takes hours):

```bash
copier copy https://github.com/florianbuetow/ai-guardrails/blueprints/rattle-cli-base my-rattle-project
cd my-rattle-project
just init
just run
```

On Apple Silicon macOS, `just vm-ci` runs the same pipeline, bootstrap included, in an x86-64 container of a Colima VM through Rosetta (`brew install colima`; the VM takes 36 GiB of memory):

```bash
cd my-rattle-project
just vm-ci
```

**Kotlin CLI:**

```bash
copier copy https://github.com/florianbuetow/ai-guardrails/blueprints/kotlin-cli-base my-kotlin-project
cd my-kotlin-project
just init
just run
```

**Scala CLI:**

```bash
copier copy https://github.com/florianbuetow/ai-guardrails/blueprints/scala-cli-base my-scala-project
cd my-scala-project
just init
just run
```

**Clojure CLI:**

```bash
copier copy https://github.com/florianbuetow/ai-guardrails/blueprints/clojure-cli-base my-clojure-project
cd my-clojure-project
just init
just run
```

**React + Vite + TypeScript:**

```bash
copier copy https://github.com/florianbuetow/ai-guardrails/blueprints/react-vite-typescript-base my-react-project
cd my-react-project
just init
just run
```

**TypeScript MCP Server:**

```bash
copier copy https://github.com/florianbuetow/ai-guardrails/blueprints/mcp-server-typescript-base my-mcp-server
cd my-mcp-server
just init
just test
```

**Node.js TypeScript CLI:**

```bash
copier copy https://github.com/florianbuetow/ai-guardrails/blueprints/node-typescript-cli-base my-cli
cd my-cli
just init
just test
```

**Portable shell scripts:**

```bash
copier copy https://github.com/florianbuetow/ai-guardrails/blueprints/shellscripts-base my-shell-project
cd my-shell-project
just init
just run
```

**ARM64 macOS assembly CLI:**

```bash
copier copy https://github.com/florianbuetow/ai-guardrails/blueprints/arm64-macos-cli-base my-arm64-project
cd my-arm64-project
just init
just run sum -
```

**MMIX assembly CLI:**

```bash
copier copy https://github.com/florianbuetow/ai-guardrails/blueprints/mmix-cli-base my-mmix-project
cd my-mmix-project
just init
just run 4
```

**Native Swift macOS application (`switftmac`):**

From a checkout of this repository:

```bash
just create switftmac ../my-macos-app
cd ../my-macos-app
just run
```

The starter is a single window with **Hello World!** centered horizontally and
vertically. The standard red title-bar button closes it; there are no demo features.
Generation automatically installs and configures every selected tool through
`just init`, with no opt-in switches. Use `just ci` to run the generated project's
checks.

Development requires Apple Silicon, macOS **26.6+**, and full **Xcode 27.0
(27A266a)** selected with `xcode-select`; generated applications target macOS
**26.0+**. See the [generated project guide](blueprints/switftmac/template/README.md.template)
for the commands and configuration.

## Features

- **Multi-step CI pipelines** with fail-fast behavior across all templates
- **Pre-commit hooks** run full CI validation automatically before each commit
- **Custom semgrep rules** ban default values, type suppressions, and sneaky fallback patterns
- **AGENTS.md** provides AI assistants with project conventions and development rules
- **Just task runner** with recipes for common tasks (init, run, test, ci, destroy)
- **Test infrastructure** with coverage thresholds and quality gates

## Available Templates

| Template | Language | Description |
|----------|----------|-------------|
| [**python-cli-base**](blueprints/python-cli-base/) | Python 3.12+ | CLI apps with [uv](https://github.com/astral-sh/uv), [ruff](https://github.com/astral-sh/ruff), [mypy](https://mypy-lang.org/), [pyright](https://github.com/microsoft/pyright), [bandit](https://github.com/PyCQA/bandit), [semgrep](https://github.com/semgrep/semgrep), [pytest](https://pytest.org/) |
| [**python-colab-base**](blueprints/python-colab-base/) | Python 3.12+ | Local-first Python + [Google Colab CLI](https://github.com/googlecolab/google-colab-cli) projects with [Jupytext](https://jupytext.readthedocs.io/) `.py` notebooks and full Python guardrails |
| [**java-cli-base**](blueprints/java-cli-base/) | Java 21+ | CLI apps with [Gradle](https://gradle.org/), [Spotless](https://github.com/diffplug/spotless), [Checkstyle](https://github.com/checkstyle/checkstyle), [Error Prone](https://github.com/google/error-prone), [SpotBugs](https://github.com/spotbugs/spotbugs), [JUnit 5](https://junit.org/) |
| [**go-cli-base**](blueprints/go-cli-base/) | Go 1.23+ | CLI apps with [golangci-lint](https://golangci-lint.run/), go vet, [staticcheck](https://staticcheck.dev/), [gosec](https://github.com/securego/gosec), [govulncheck](https://golang.org/x/vuln/cmd/govulncheck) |
| [**elixir-otp-base**](blueprints/elixir-otp-base/) | Elixir 1.17+ | OTP apps with [Credo](https://github.com/rrrene/credo), [Dialyxir](https://github.com/jeremyjh/dialyxir), [Sobelow](https://github.com/nccgroup/sobelow), [mix_audit](https://github.com/mirego/mix_audit), [ExUnit](https://hexdocs.pm/ex_unit/) |
| [**cpp-cli-base**](blueprints/cpp-cli-base/) | C++23 | CLI apps with [CMake](https://cmake.org/), [clang-format](https://clang.llvm.org/docs/ClangFormat.html), [clang-tidy](https://clang.llvm.org/extra/clang-tidy/), [cppcheck](https://github.com/danmar/cppcheck), [flawfinder](https://github.com/david-a-wheeler/flawfinder), [GoogleTest](https://github.com/google/googletest) |
| [**cpp-3dgame-base**](blueprints/cpp-3dgame-base/) | C++23 | 3D game apps with [CMake](https://cmake.org/), [clang-format](https://clang.llvm.org/docs/ClangFormat.html), [clang-tidy](https://clang.llvm.org/extra/clang-tidy/), [cppcheck](https://github.com/danmar/cppcheck), [flawfinder](https://github.com/david-a-wheeler/flawfinder), [GoogleTest](https://github.com/google/googletest) |
| [**godot-cpp-3dgame-base**](blueprints/godot-cpp-3dgame-base/) | Godot 4.8, C++23 | Playable 3D game with a native GDExtension, CMake/Ninja, Forward+ rendering and exports for macOS, Windows and Linux |
| [**unreal-cpp-3dgame-base**](blueprints/unreal-cpp-3dgame-base/) | Unreal Engine 5.9.0, C++ | Editable rotating cube, first-person controls, Unreal Automation tests and Development and Shipping packages |
| [**raspberry-pi-cpp-base**](blueprints/raspberry-pi-cpp-base/) | C++20, Linux ARM64 | Raspberry Pi apps with GCC and Clang builds, CMake/Ninja, Docker, NEON-ready interfaces, architecture checks, static analysis, sanitizers, coverage, CLI and installed-artifact tests |
| [**rust-cli-base**](blueprints/rust-cli-base/) | Rust 2024 | CLI apps with [clippy](https://github.com/rust-lang/rust-clippy), [cargo-geiger](https://github.com/geiger-rs/cargo-geiger), [cargo-machete](https://github.com/bnjbvr/cargo-machete), [cargo-deny](https://github.com/EmbarkStudios/cargo-deny), [cargo-nextest](https://github.com/nextest-rs/nextest), [grcov](https://github.com/mozilla/grcov) |
| [**blood-cli-base**](blueprints/blood-cli-base/) | Blood 0.0.30 (pre-alpha) | CLI apps for macOS, Linux and Windows with [Blood](https://github.com/anomalyco/blood) `check`, `lint`, dead-code detection, property tests and AddressSanitizer runs, capability ceilings per package, [Semgrep](https://semgrep.dev/), [codespell](https://github.com/codespell-project/codespell), [ShellCheck](https://www.shellcheck.net/) and [shfmt](https://github.com/mvdan/sh) |
| [**mojo-cli-base**](blueprints/mojo-cli-base/) | Mojo 1.3.0 | CLI apps built from the official [Mojo](https://mojolang.org/) toolchain: `mojo format`, `mojo build --Werror`, docstring diagnostics, `std.testing` unit and property tests, AddressSanitizer and ThreadSanitizer runs, plus [Semgrep](https://semgrep.dev/), [Gitleaks](https://github.com/gitleaks/gitleaks), [codespell](https://github.com/codespell-project/codespell), [ShellCheck](https://www.shellcheck.net/) and [pip-audit](https://github.com/pypa/pip-audit) |
| [**rattle-cli-base**](blueprints/rattle-cli-base/) | Rattle | Verified CLIs on x86-64 Linux, or on Apple Silicon macOS through `just vm-ci` (Colima with Rosetta): Bazel proof checking down to the executable ([Rattle](https://github.com/anthropics/rattle), AnTT), proof-integrity and FFI rules, the Rattle formatter, a pinned toolchain audit, and `#[test]` runs |
| [**kotlin-cli-base**](blueprints/kotlin-cli-base/) | Kotlin 2.1+ | CLI apps with [Gradle](https://gradle.org/), [ktlint](https://pinterest.github.io/ktlint/), [detekt](https://detekt.dev/), [Kover](https://github.com/Kotlin/kotlinx-kover), [Konsist](https://docs.konsist.lemonappdev.com/), [JUnit 5](https://junit.org/) |
| [**scala-cli-base**](blueprints/scala-cli-base/) | Scala 3.3 LTS | CLI apps with [sbt](https://www.scala-sbt.org/), [Scalafmt](https://scalameta.org/scalafmt/), [Scalafix](https://scalacenter.github.io/scalafix/), [WartRemover](https://www.wartremover.org/), [MUnit](https://scalameta.org/munit/), [ArchUnit](https://www.archunit.org/), and [scoverage](https://github.com/scoverage/sbt-scoverage) |
| [**clojure-cli-base**](blueprints/clojure-cli-base/) | Clojure 1.12+ | CLI apps with Clojure CLI, `deps.edn`, [tools.build](https://clojure.org/guides/tools_build), [cljfmt](https://github.com/weavejester/cljfmt), [clj-kondo](https://github.com/clj-kondo/clj-kondo), [Eastwood](https://github.com/jonase/eastwood), [Malli](https://github.com/metosin/malli), [Kaocha](https://github.com/lambdaisland/kaocha), and [test.check](https://github.com/clojure/test.check) |
| [**react-vite-typescript-base**](blueprints/react-vite-typescript-base/) | React + Vite + TypeScript | Vite apps with [Prettier](https://prettier.io/), [oxlint](https://oxc.rs/docs/guide/usage/linter.html), [TypeScript](https://www.typescriptlang.org/), [knip](https://knip.dev/), [Vitest](https://vitest.dev/), [Playwright](https://playwright.dev/) |
| [**mcp-server-typescript-base**](blueprints/mcp-server-typescript-base/) | TypeScript + MCP SDK v2 | Stdio MCP servers with [`@modelcontextprotocol/server`](https://ts.sdk.modelcontextprotocol.io/v2/), Zod v4, [TypeScript](https://www.typescriptlang.org/), [oxlint](https://oxc.rs/docs/guide/usage/linter.html), [knip](https://knip.dev/), [dependency-cruiser](https://github.com/sverweij/dependency-cruiser), and [Vitest](https://vitest.dev/) |
| [**node-typescript-cli-base**](blueprints/node-typescript-cli-base/) | Node.js 24+ TypeScript | CLI apps with [Prettier](https://prettier.io/), [oxlint](https://oxc.rs/docs/guide/usage/linter.html), [TypeScript](https://www.typescriptlang.org/), [knip](https://knip.dev/), [dependency-cruiser](https://github.com/sverweij/dependency-cruiser), [ts-archunit](https://github.com/nielspeter/ts-archunit), [CodeQL](https://codeql.github.com/), [Gitleaks](https://github.com/gitleaks/gitleaks), [Vitest](https://vitest.dev/), [fast-check](https://fast-check.dev/), [StrykerJS](https://stryker-mutator.io/), [publint](https://publint.dev/), and [arethetypeswrong](https://arethetypeswrong.github.io/) |
| [**shellscripts-base**](blueprints/shellscripts-base/) | POSIX shell | Portable shell projects with [ShellCheck](https://www.shellcheck.net/), [shfmt](https://github.com/mvdan/sh), [checkbashisms](https://tracker.debian.org/pkg/devscripts), Bash, dash, BusyBox ash, ksh, zsh, [Semgrep](https://semgrep.dev/), [codespell](https://github.com/codespell-project/codespell), [Bats](https://github.com/bats-core/bats-core), [ShellSpec](https://shellspec.info/), and [kcov](https://github.com/SimonKagstrom/kcov) |
| [**arm64-macos-cli-base**](blueprints/arm64-macos-cli-base/) | ARM64 assembly (Apple Silicon) | Hand-written assembly CLIs with the [Clang integrated assembler](https://clang.llvm.org/docs/index.html), [llvm-objdump](https://llvm.org/docs/CommandGuide/llvm-objdump.html), [FileCheck](https://llvm.org/docs/CommandGuide/FileCheck.html), [llvm-readobj](https://llvm.org/docs/CommandGuide/llvm-readobj.html), [llvm-mca](https://llvm.org/docs/CommandGuide/llvm-mca.html), [Semgrep](https://semgrep.dev/), `nm`/`otool`/`lipo`/`codesign` binary validation, and assembly unit tests |
| [**switftmac**](blueprints/switftmac/) | Swift 6.4 + SwiftUI | Minimal Hello World window for macOS 26+, with CLI builds through XcodeGen and `xcodebuild`; mandatory formatting, SwiftLint/SwiftSyntax checks, Semgrep, Gitleaks, OSV-Scanner, Swift Testing, XCTest/XCUIAutomation, ViewInspector, snapshot and property-testing libraries, accessibility audits, sanitizers, coverage, performance checks, and bundle validation |
| [**mmix-cli-base**](blueprints/mmix-cli-base/) | MMIX assembly | Self-contained MMIX CLIs with vendored, pinned MMIXware (`mmixal`, `mmix`, `mmotype`), one cross-platform C guard/CI driver, exact capability allowlists, vendor hashes, MMIX unit tests, declarative CLI/state tests, 80% instruction coverage, and no validation-time network access |
| [**ai-docs**](blueprints/ai-docs/) | Any | Agent-oriented knowledge base (`docs/`, `ARCHITECTURE.md`, a doc-gardening skill for Codex and Claude Code, and a map of all of it in `AGENTS.md`) added to an existing project with `newaidocs`, following OpenAI's [harness engineering](https://openai.com/index/harness-engineering/) layout; refuses to overwrite existing files, and fails with a warning when git would ignore them |

## Validation Tools by Language

Every project template runs the same CI check categories via `just ci`. The table below shows which tool handles each check for each language.

| Check | Python | Java | Go | Elixir | C++ | C++ 3D Game | Rust | Kotlin | Scala | Clojure | React/Vite/TypeScript | TypeScript MCP | Node.js TypeScript CLI | Shell scripts | ARM64 macOS assembly | Mojo |
|-------|--------|------|----|--------|-----|-------------|------|--------|-------|---------|-----------------------|----------------|------------------------|---------------| ---------------------- |------|
| Formatting | [ruff](https://github.com/astral-sh/ruff) | [Spotless](https://github.com/diffplug/spotless) | [gofumpt](https://github.com/mvdan/gofumpt) | mix format | [clang-format](https://clang.llvm.org/docs/ClangFormat.html) | [clang-format](https://clang.llvm.org/docs/ClangFormat.html) | [rustfmt](https://github.com/rust-lang/rustfmt) | [ktlint](https://pinterest.github.io/ktlint/) | [Scalafmt](https://scalameta.org/scalafmt/) | [cljfmt](https://github.com/weavejester/cljfmt) | [Prettier](https://prettier.io/) | [Prettier](https://prettier.io/) | [Prettier](https://prettier.io/) | [shfmt](https://github.com/mvdan/sh) | `format-asm.sh` (hygiene only) | `mojo format` |
| Style | [ruff](https://github.com/astral-sh/ruff) | [Checkstyle](https://github.com/checkstyle/checkstyle) | [gofumpt](https://github.com/mvdan/gofumpt) | mix format | [clang-tidy](https://clang.llvm.org/extra/clang-tidy/) | [clang-tidy](https://clang.llvm.org/extra/clang-tidy/) | [rustfmt](https://github.com/rust-lang/rustfmt) | [ktlint](https://pinterest.github.io/ktlint/) | [Scalafix](https://scalacenter.github.io/scalafix/) | [clj-kondo](https://github.com/clj-kondo/clj-kondo) | [Prettier](https://prettier.io/) | [Prettier](https://prettier.io/) + [oxlint](https://oxc.rs/docs/guide/usage/linter.html) | [Prettier](https://prettier.io/) + [oxlint](https://oxc.rs/docs/guide/usage/linter.html) | [ShellCheck](https://www.shellcheck.net/) | `lint-asm.sh` | `mblack --check` |
| Type checking | [mypy](https://mypy-lang.org/) | [Error Prone](https://github.com/google/error-prone) | go vet | Dialyzer | [cppcheck](https://github.com/danmar/cppcheck) | [cppcheck](https://github.com/danmar/cppcheck) | cargo check + [clippy](https://github.com/rust-lang/rust-clippy) | kotlinc | scalac + [WartRemover](https://www.wartremover.org/) | clj-kondo + Malli contracts | [tsc](https://www.typescriptlang.org/) | [tsc](https://www.typescriptlang.org/) | [tsc](https://www.typescriptlang.org/) | — | — (no type system) | `mojo build --Werror` |
| Semantic/project analysis | [pyright](https://github.com/microsoft/pyright) | javac -Xlint:all -Werror | [staticcheck](https://staticcheck.dev/) | mix compile --warnings-as-errors | — | — | — | kotlinc allWarningsAsErrors | scalac strict warnings + `-Werror` | [clojure-lsp](https://clojure-lsp.io/) + compile/load checks + Eastwood | tsc -b | tsc | tsc + [CodeQL](https://codeql.github.com/) data-flow | ShellCheck + Bash/dash/BusyBox ash/ksh/zsh syntax checks + checkbashisms | Clang integrated assembler (`-Wa,--fatal-warnings`) | `mojo doc --diagnose-missing-doc-strings` |
| Security | [bandit](https://github.com/PyCQA/bandit) | [SpotBugs](https://github.com/spotbugs/spotbugs) | [gosec](https://github.com/securego/gosec) | [Sobelow](https://github.com/nccgroup/sobelow) | [flawfinder](https://github.com/david-a-wheeler/flawfinder) | [flawfinder](https://github.com/david-a-wheeler/flawfinder) | [cargo-geiger](https://github.com/geiger-rs/cargo-geiger) | [detekt](https://detekt.dev/) | [Find Security Bugs](https://find-sec-bugs.github.io/) | [clj-holmes](https://github.com/clj-holmes/clj-holmes) | [oxlint](https://oxc.rs/docs/guide/usage/linter.html) (no-eval) | [oxlint](https://oxc.rs/docs/guide/usage/linter.html) (no-eval) | [oxlint](https://oxc.rs/docs/guide/usage/linter.html) + [CodeQL](https://codeql.github.com/) + [Gitleaks](https://github.com/gitleaks/gitleaks) | [Semgrep](https://semgrep.dev/) security rules | [Semgrep](https://semgrep.dev/) policy + `nm`/`otool` allowlists + `codesign` | [Gitleaks](https://github.com/gitleaks/gitleaks) + [Semgrep](https://semgrep.dev/) no-unsafe rule |
| Dependency hygiene | [deptry](https://deptry.com/) | [Gradle](https://gradle.org/) buildHealth | go mod tidy | mix deps.unlock --check-unused | [IWYU](https://github.com/include-what-you-use/include-what-you-use) | [IWYU](https://github.com/include-what-you-use/include-what-you-use) + [Conan](https://conan.io/) lockfile-pinned deps | [cargo-machete](https://github.com/bnjbvr/cargo-machete) | [dependency-analysis](https://github.com/autonomousapps/dependency-analysis-gradle-plugin) | sbt-explicit-dependencies + dependency lock | [unused-deps](https://github.com/borkdude/unused-deps) + clj-kondo | [knip](https://knip.dev/) | [knip](https://knip.dev/) | [knip](https://knip.dev/) + [publint](https://publint.dev/) + [arethetypeswrong](https://arethetypeswrong.github.io/) | — | exact-equality import and dylib allowlists | `uv lock --check` |
| Spell checking | [codespell](https://github.com/codespell-project/codespell) | [codespell](https://github.com/codespell-project/codespell) | [codespell](https://github.com/codespell-project/codespell) | [codespell](https://github.com/codespell-project/codespell) | [codespell](https://github.com/codespell-project/codespell) | [codespell](https://github.com/codespell-project/codespell) | [codespell](https://github.com/codespell-project/codespell) | [codespell](https://github.com/codespell-project/codespell) | [codespell](https://github.com/codespell-project/codespell) | [codespell](https://github.com/codespell-project/codespell) | [codespell](https://github.com/codespell-project/codespell) | [codespell](https://github.com/codespell-project/codespell) | [codespell](https://github.com/codespell-project/codespell) | [codespell](https://github.com/codespell-project/codespell) | [codespell](https://github.com/codespell-project/codespell) | [codespell](https://github.com/codespell-project/codespell) |
| Custom rules | [semgrep](https://github.com/semgrep/semgrep) | [semgrep](https://github.com/semgrep/semgrep) | [semgrep](https://github.com/semgrep/semgrep) | Custom [Credo](https://github.com/rrrene/credo) checks | [semgrep](https://github.com/semgrep/semgrep) | [semgrep](https://github.com/semgrep/semgrep) | [semgrep](https://github.com/semgrep/semgrep) | [semgrep](https://github.com/semgrep/semgrep) | Custom Scalafix + [semgrep](https://github.com/semgrep/semgrep) | [semgrep](https://github.com/semgrep/semgrep) + clj-kondo config | [semgrep](https://github.com/semgrep/semgrep) | [semgrep](https://github.com/semgrep/semgrep) + stdio stdout protection | [semgrep](https://github.com/semgrep/semgrep) + no shell execution | [Semgrep](https://semgrep.dev/) | [semgrep](https://github.com/semgrep/semgrep) (generic) + `verify-abi.sh` | [semgrep](https://github.com/semgrep/semgrep) (generic) |
| Vulnerability scan | [pip-audit](https://github.com/pypa/pip-audit) | — | [govulncheck](https://golang.org/x/vuln/cmd/govulncheck) | mix deps.audit + hex.audit | — | — | [cargo-deny](https://github.com/EmbarkStudios/cargo-deny) | — | — | — | npm audit | npm audit | — (local-only by design) | — | — (no dependencies) | [pip-audit](https://github.com/pypa/pip-audit) (toolchain environment) |
| Testing | [pytest](https://pytest.org/) | [JUnit 5](https://junit.org/) | go test | [ExUnit](https://hexdocs.pm/ex_unit/) | [GoogleTest](https://github.com/google/googletest) | [GoogleTest](https://github.com/google/googletest) + headless Vulkan/MoltenVK render test | [cargo-nextest](https://github.com/nextest-rs/nextest) | [JUnit 5](https://junit.org/) + [Kover](https://github.com/Kotlin/kotlinx-kover) | [MUnit](https://scalameta.org/munit/) + [scoverage](https://github.com/scoverage/sbt-scoverage) | clojure.test + [Kaocha](https://github.com/lambdaisland/kaocha) + [test.check](https://github.com/clojure/test.check) | [Vitest](https://vitest.dev/) + [Playwright](https://playwright.dev/) | [Vitest](https://vitest.dev/) + real MCP clients | [Vitest](https://vitest.dev/) + [fast-check](https://fast-check.dev/) + type tests + CLI black-box + packed artifact + [StrykerJS](https://stryker-mutator.io/) | Executable `test/test*.sh` + [Bats](https://github.com/bats-core/bats-core) + [ShellSpec](https://shellspec.info/) + [kcov](https://github.com/SimonKagstrom/kcov) coverage | assembly unit executables + CLI black-box + [FileCheck](https://llvm.org/docs/CommandGuide/FileCheck.html) disassembly | `std.testing` + `std.testing.prop`, rerun under AddressSanitizer and ThreadSanitizer |
| Meta-linter | — | — | [golangci-lint](https://golangci-lint.run/) | [Credo](https://github.com/rrrene/credo) | — | — | — | — | — | [Eastwood](https://github.com/jonase/eastwood) | [oxlint](https://oxc.rs/docs/guide/usage/linter.html) | [oxlint](https://oxc.rs/docs/guide/usage/linter.html) | [oxlint](https://oxc.rs/docs/guide/usage/linter.html) | — | — | — |
| Architecture | [pytestarch](https://github.com/zyskarch/pytestarch) | [ArchUnit](https://www.archunit.org/) | [arch-go](https://github.com/arch-go/arch-go) | [ex_arch_unit](https://hex.pm/packages/ex_arch_unit) | — | — | — | [Konsist](https://docs.konsist.lemonappdev.com/) | [ArchUnit](https://www.archunit.org/) + semantic Scalafix | [clj-depend](https://cljdoc.org/d/com.fabiodomingues/clj-depend/0.11.1) | [dependency-cruiser](https://github.com/sverweij/dependency-cruiser) | [dependency-cruiser](https://github.com/sverweij/dependency-cruiser) | [dependency-cruiser](https://github.com/sverweij/dependency-cruiser) + [ts-archunit](https://github.com/nielspeter/ts-archunit) | — | `verify-layering.sh` (object-file imports) | `check-architecture.sh` (import direction) |

See each template's README for tool details and configuration.

The `switftmac` template adds native-application checks that do not map cleanly to the older
language matrix: Swift 6 strict compiler diagnostics, SwiftLint and SwiftSyntax analysis,
XcodeGen architecture boundaries, Semgrep and Gitleaks security checks, exact SwiftPM locks
with OSV-Scanner, Swift Testing, PropertyBased and ViewInspector test dependencies,
XCTest/XCUIAutomation UI and accessibility tests, snapshots, `xccov` coverage,
AddressSanitizer, ThreadSanitizer, Main Thread Checker,
performance measurements, DocC validation, and signed `.app` bundle inspection.
`just init` establishes the initial runner-bound performance baseline. CI requires that baseline
and never updates it; `just performance-baseline` is the explicit recalibration command when the
reviewed runner changes.

The MMIXAL template supports GCC/Clang on macOS/Linux and MSVC on Windows. It is deliberately self-contained. It builds vendored generated MMIXware C sources and its validator locally, then uses `mmixal`, `mmotype`, and `mmix` for assembly, object structure, runtime, state, and instruction-profile checks. It does not use Semgrep, Gitleaks, codespell, external rule packs, containers, hosted APIs, or downloaded validation data.

The Blood template pins Blood 0.0.30, which is pre-alpha. `blood check` covers types, ownership and package boundaries, `blood lint` fails on warnings and advice, and `blood lint --dead` finds unreachable definitions. The three packages form `cli -> application -> domain`: the compiler rejects upward imports and dependency cycles, and a manifest check keeps host capabilities in the `cli` package only. Tests run with `blood test`, again under AddressSanitizer, and as a black-box test of the built executable. There is no formatting, coverage or vulnerability-scan step because Blood has no tool for any of them yet. The generated CI was run on Apple Silicon macOS; Linux and Windows are supported by Blood (Windows experimentally) but the template was not run there.

The Mojo template pins Mojo 1.3.0 through uv and uses only the official toolchain. `mojo build --Werror` covers types, ownership and warnings, `mojo doc --diagnose-missing-doc-strings` requires complete docstrings, and the `std.testing` tests also run under AddressSanitizer and ThreadSanitizer. A shell check enforces `main -> cli -> application -> domain`. Semgrep has no Mojo parser, so its rules are text patterns. Mojo reports no code coverage and `--warn-on-unstable-apis` flags `print` in 1.3.0, so neither is a gate. Only Apple Silicon macOS was run; Linux is unverified.

The shell scripts template targets both macOS and Linux. Its CI parses the POSIX source with Bash, dash, BusyBox ash, ksh, and zsh, while `checkbashisms` rejects shell-specific constructs that would break `/bin/sh` portability.

### Unreal Engine validation

Run `just test-unreal-cpp-contracts` without an engine to verify project names, rendered files, target declarations, recipes and violation fixtures. The `just baseline-unreal-cpp-3dgame-base` and `just test-unreal-cpp-3dgame-base` suites require an installed engine and a working graphics device. Both run the generated project's `just init` and `just ci`. The latter also injects violations one at a time and requires each intended diagnostic. These engine checks are included in the repository's full test suite.

### Godot desktop validation

The [desktop workflow](.github/workflows/godot-cpp.yml) builds debug and release extensions on macOS, Windows and Linux. Each runner runs GoogleTest and sanitizers, opens and closes the main scene in the headless editor, checks movement, jumping and collection, then launches the exported game from a separate directory.

Linux also runs the full generated CI and all 10 violation cases under Xvfb with software Vulkan. The [initial desktop validation](https://github.com/florianbuetow/ai-guardrails/actions/runs/52393516180) passed on all three platforms. Local macOS testing also covered Metal rendering and all 10 violations. Windows rendering and violation tests remain unverified.

## Add agentic reviews to any project

The language-independent [`ai-review`](blueprints/ai-review/) blueprint adds
agentic review to an existing project of any language. It supports **Claude, Codex,
and Grok** through their locally installed, authenticated CLIs. Installation and
execution use Bash and jq, with Git and just; no Python or uv is required.

Run `newaireview` from the target project, or invoke
`project-setup/setup-project-ai-review-claude.sh` by absolute path. The installer
preserves existing justfile and README content, adds the review commands and README
license notices, and rolls back failed installation. Set an explicit model for each
provider you intend to use in `config/ai-review/config.json`.

```sh
just ci-ai                               # Show providers, agents and usage
just ci-ai-codex diff all                # All reviewers: uncommitted changes
just ci-ai-claude global specs-review    # One reviewer: the current project
just ci-ai-grok commit all               # All reviewers: latest commit
just ci-ai-codex commit security abc123  # One reviewer: a specific commit
just ci-ai-codex commit all abc123       # All reviewers: a specific commit
```

`diff` includes staged and unstaged tracked changes against HEAD and nonignored
untracked files. `commit` reviews the changes introduced by HEAD or the supplied
hash against its first parent; initial commits are compared with an empty tree.
`global` reviews the current project. Historical commit review currently rejects
trees containing symlinks or submodules.

The eight reviewers cover **correctness, security, performance, architecture,
test coverage, error handling, adversarial review, and specifications/documentation**.
Specs review first establishes project intent, then checks documentation for
contradictions and gaps and correlates its claims with code. Prompt files include
shared Markdown fragments through `{{BASENAME}}`; every session receives a complete
rendered prompt.

Reviewers run in parallel, followed by fresh, independent finding verifiers. Agents
must not modify project files or execute tests. Their sole permitted write is their
assigned timestamped Markdown report under `~/reports/ai-review/`. The launcher also
records structured results and session logs in a unique configured run directory.

- **High:** contradicts documented project intent, architecture, requirements or goals.
- **Medium:** violates an engineering principle without an established project-goal contradiction.
- **Low:** minor, readily corrected issues.

Verified high findings fail the command. Medium and low findings are reported;
execution errors and incomplete reviews also fail. Ordinary `just ci` remains separate.

Validation: `just test-ai-review` runs 26 offline installer and runner scenarios.
`just test-ai-review-live <provider> <model>` is an explicit, opt-in test against
synthetic code. Claude, Codex and Grok passed the real reviewer/verifier/report flow
on macOS on 2026-11-02. This verifies integration, not general review accuracy;
Linux and broader reviewer-quality evaluation remain unverified.

## Highly Recommended Companion Tools

These two tools complement AI Guardrails and are strongly recommended for any AI-assisted development workflow.

### [Guard](https://github.com/florianbuetow/guard) — Protect Files from AI Modifications

When AI agents work on your codebase, they sometimes modify unrelated files in an attempt to "fix" cascading issues. Guard lets you lock down file permissions so that the AI simply cannot touch files you want left alone. Toggle protection on individual files, collections, or use interactive mode for a fast workflow.

Use Guard alongside AI Guardrails to keep your project structure, configuration files, and critical modules safe while the AI works on the parts you want changed.

### [Claude Code Plugins](https://github.com/florianbuetow/claude-code) — Code Quality, Security, and Project Planning Skills

A collection of Claude Code plugins that bring automated design analysis, security auditing, and specification writing into your workflow:

- **SOLID Principles** — Audit any class or module against all five SOLID principles (SRP, OCP, LSP, ISP, DIP) with severity-rated findings and concrete refactoring suggestions.
- **Beyond SOLID Principles** — Architecture-level analysis covering ten principles (Separation of Concerns, DRY, Law of Demeter, Loose Coupling, KISS, YAGNI, and more) for catching structural rot across module and service boundaries.
- **Archibald** — Software architecture quality assessment across six dimensions: architectural smells, antipatterns, metrics, dependencies, risks, and technical debt.
- **K.I.S.S.** — Code and architecture simplicity analyzer covering complexity, over-abstraction, redundancy, and architectural bloat.
- **AppSec** — Comprehensive application security toolbox with 62 security skills, 8 frameworks (OWASP, STRIDE, PASTA, LINDDUN, MITRE ATT&CK), 6 red team personas, and depth modes from quick to expert.
- **Spec Writer** — Guided specification writing that produces five layered documents (Vision, Business Requirements, Software Requirements, Architecture, and Test Verification) through an interactive interview process.
- **Spec-DD** — Specification-driven development workflow orchestrator with language-aware test scenario generation, automatic test execution, and artifact traceability.
- **Explain System Tradeoffs** — Distributed system tradeoff analysis covering consistency, availability, latency, and data distribution decisions.
- **Retrospective** — Developer-AI workflow analysis with session log reviews and feedback loop integration.

Use these plugins after scaffolding a project with AI Guardrails to maintain code quality as the codebase grows and to plan new features with proper specifications before writing code.

## Prerequisites

- **git** - Version control system
- **just** - Command runner ([installation guide](https://github.com/casey/just#installation))
- **copier** - Template engine ([installation guide](https://copier.readthedocs.io/))

Each template has its own language-specific prerequisites. See the template READMEs for details:
[Python](blueprints/python-cli-base/) | [Python Colab](blueprints/python-colab-base/) | [Java](blueprints/java-cli-base/) | [Go](blueprints/go-cli-base/) | [Elixir](blueprints/elixir-otp-base/) | [C++](blueprints/cpp-cli-base/) | [C++ 3D Game](blueprints/cpp-3dgame-base/) | [Godot C++ 3D Game](blueprints/godot-cpp-3dgame-base/) | [Unreal C++ 3D Game](blueprints/unreal-cpp-3dgame-base/) | [Raspberry Pi C++](blueprints/raspberry-pi-cpp-base/) | [Rust](blueprints/rust-cli-base/) | [Blood](blueprints/blood-cli-base/) | [Mojo](blueprints/mojo-cli-base/) | [Rattle](blueprints/rattle-cli-base/) | [Kotlin](blueprints/kotlin-cli-base/) | [Scala](blueprints/scala-cli-base/) | [Clojure](blueprints/clojure-cli-base/) | [React/Vite/TypeScript](blueprints/react-vite-typescript-base/) | [TypeScript MCP](blueprints/mcp-server-typescript-base/) | [Node.js TypeScript CLI](blueprints/node-typescript-cli-base/) | [Shell scripts](blueprints/shellscripts-base/) | [ARM64 macOS assembly](blueprints/arm64-macos-cli-base/) | [Swift macOS](blueprints/switftmac/) | [MMIX assembly](blueprints/mmix-cli-base/)

## Installation

Clone this repository:

```bash
git clone https://github.com/florianbuetow/ai-guardrails.git
cd ai-guardrails
```

## Usage

### Creating a New Project

**Method 1: Using the just command (recommended)**

```bash
cd ai-guardrails
just create python-cli-base ~/projects/my-awesome-project
cd ~/projects/my-awesome-project
just init
just run
```

The `just create` command takes two arguments:
1. Template name (e.g., `python-cli-base`, `python-colab-base`, `java-cli-base`, `go-cli-base`, `elixir-otp-base`, `cpp-cli-base`, `cpp-3dgame-base`, `godot-cpp-3dgame-base`, `unreal-cpp-3dgame-base`, `raspberry-pi-cpp-base`, `rust-cli-base`, `blood-cli-base`, `mojo-cli-base`, `rattle-cli-base`, `kotlin-cli-base`, `scala-cli-base`, `clojure-cli-base`, `react-vite-typescript-base`, `mcp-server-typescript-base`, `node-typescript-cli-base`, `shellscripts-base`, `arm64-macos-cli-base`, `switftmac`, or `mmix-cli-base`)
2. Target directory (absolute or relative path where the project will be created)

**Method 2: Using Copier directly**

```bash
copier copy /path/to/ai-guardrails/blueprints/python-cli-base my-awesome-project
cd my-awesome-project
just init
just run
```

### Adding AI Docs to an Existing Project

The `ai-docs` template adds a knowledge base to the current directory instead of creating a
project: `docs/` (with a `README.md` that explains the layout), a root `ARCHITECTURE.md`, a
doc-gardening skill that Codex and Claude Code both find, and a Documentation section in
`AGENTS.md` that teaches agents what each folder and file is for:

```bash
cd ~/projects/my-awesome-project
newaidocs    # or: /path/to/ai-guardrails/project-setup/setup-project-ai-docs-claude.sh
```

It exits with code 1 without changing anything when `docs` or `ARCHITECTURE.md` already exists,
or when the project has a `CLAUDE.md` or a symlinked `AGENTS.md`.
After installing, it exits with code 1 and a warning when git would ignore the new files.

## Development

### Run Tests

```bash
cd ai-guardrails
just test                             # Run all language suites (baseline + violation tests)
just test-python-cli-base             # Run Python baseline + violation tests
just test-python-colab-base           # Run Python Colab baseline + violation tests
just test-java-cli-base               # Run Java baseline + violation tests
just test-go-cli-base                 # Run Go baseline + violation tests
just test-elixir-otp-base             # Run Elixir baseline + violation tests
just test-cpp-cli-base                # Run C++ baseline + violation tests
just test-cpp-3dgame-base             # Run C++ 3D game baseline + violation tests
just test-rust-cli-base               # Run Rust baseline + violation tests
just test-blood-cli-base              # Run Blood baseline + violation tests
just test-mojo-cli-base               # Run Mojo baseline + violation tests
just test-rattle-cli-base-contracts   # Run Rattle render contracts and static guardrail violations (any host)
just test-rattle-cli-base             # Run Rattle baseline + violation tests (x86-64 Linux with AVX2)
just test-kotlin-cli-base             # Run Kotlin baseline + violation tests
just test-scala-cli-base              # Run Scala baseline + violation tests
just test-clojure-cli-base            # Run Clojure baseline + violation tests
just test-react-vite-typescript-base  # Run React/Vite/TypeScript baseline + violation tests
just test-mcp-server-typescript-base  # Run TypeScript MCP server baseline + violation tests
just test-node-typescript-cli-base    # Run Node.js TypeScript CLI baseline + violation tests
just test-shellscripts-base           # Run shell scripts baseline + violation tests
just test-shellscripts-base-linux     # Run shell scripts tests in a Linux container
just test-arm64-macos-cli-base        # Run ARM64 macOS assembly baseline + violation tests
just test-godot-cpp-contracts        # Validate Godot C++ render and fixture contracts
just test-godot-cpp-3dgame-base      # Run host Godot C++ CI and violations
just test-unreal-cpp-contracts       # Validate Unreal C++ render and fixture contracts
just test-unreal-cpp-3dgame-base     # Run host Unreal C++ CI and violations
just test-raspberry-pi-cpp-contracts  # Validate rendered Pi template contracts without Docker
just test-raspberry-pi-cpp-base       # Run Pi C++ CI and violations in Linux ARM64 containers
just test-switftmac                   # Run Swift macOS baseline + violation tests
just test-mmix-cli-base               # Run MMIX assembly baseline + violation tests
just test-ai-docs                     # Run AI docs installer tests
just test-create                      # Smoke-test `just create` for every project template, then run its CI
just ci                               # Full repo CI suite, quiet: prints start/done per step, details only on failure
just ci-verbose                       # Full repo CI suite, verbose: streams the full output of every step
```

The Raspberry Pi suite requires a running Docker daemon with `linux/arm64`
support. Its rendered test project is bind-mounted into the container, so set
`TMPDIR` to a host directory shared with Docker when the daemon cannot mount the
operating system's default temporary directory (for example, with Colima).

`just ci` and `just ci-verbose` run the exact same steps (`check`, `test-prerequisites`,
`test-shellscripts-base-contracts`, `test-godot-cpp-contracts`, `test-unreal-cpp-contracts`, `test-raspberry-pi-cpp-contracts`, `test-switftmac-contracts`, `code-spell`, `code-semgrep`, `code-shellcheck`,
`test-info`, `test`, `test-create`) and only
differ in output verbosity. `ci` announces the start and completion of each step
with a checkmark, suppressing per-step details unless a step fails (then it prints
that step's full output and exits 1); `ci-verbose` streams every step's output.

Each language suite now runs two phases:
1. Baseline test: generate a clean project and verify `just ci` succeeds.
2. Violation tests: for every folder under `violations/<language>/`, generate a fresh project, confirm baseline `just ci` passes, overlay the violation files, then assert `just ci` fails.

This verifies both directions of the guardrails: valid generated projects pass, and known-bad patterns are rejected.

`just test-create` adds a repo-level smoke test on top: it runs `just create` for every project template (all but `ai-docs`), then `just ci` inside each generated project, exercising the scaffolding path end to end. It is also part of the repository's own `just ci-verbose`.

### Inspecting Template Dependencies

To list the direct library dependencies (and their version pins) declared by every template:

```bash
cd ai-guardrails
just show-libs
```

### Updating the Template Repository

To get the latest template features, configurations, and fixes:

```bash
cd ai-guardrails
just update
```

This updates the ai-guardrails repository itself (via `git pull`). Existing projects created from the template are not affected.

## Repository Structure

```
ai-guardrails/
├── blueprints/                              # Copier-based project templates
│   ├── python-cli-base/                     # Python CLI template (README, copier.yml, template/)
│   ├── python-colab-base/                   # Python + Google Colab template (README, copier.yml, template/)
│   ├── java-cli-base/                       # Java CLI template
│   ├── go-cli-base/                         # Go CLI template
│   ├── elixir-otp-base/                     # Elixir OTP template
│   ├── cpp-cli-base/                        # C++ CLI template
│   ├── cpp-3dgame-base/                     # C++ 3D game template
│   ├── godot-cpp-3dgame-base/              # Godot C++ GDExtension template
│   ├── unreal-cpp-3dgame-base/             # Unreal Engine C++ rotating cube
│   ├── raspberry-pi-cpp-base/               # 64-bit Raspberry Pi C++ template
│   ├── rust-cli-base/                       # Rust CLI template
│   ├── blood-cli-base/                      # Blood CLI template
│   ├── mojo-cli-base/                       # Mojo CLI template
│   ├── rattle-cli-base/                     # Rattle verified CLI template
│   ├── kotlin-cli-base/                     # Kotlin CLI template
│   ├── scala-cli-base/                      # Scala CLI template
│   ├── clojure-cli-base/                    # Clojure CLI template
│   ├── react-vite-typescript-base/          # React + Vite + TypeScript template
│   ├── mcp-server-typescript-base/          # TypeScript MCP server template
│   ├── node-typescript-cli-base/            # Node.js TypeScript CLI template
│   ├── shellscripts-base/                   # Portable shell script template
│   ├── arm64-macos-cli-base/                # ARM64 macOS assembly CLI template
│   ├── switftmac/                            # Native Swift macOS application template
│   ├── mmix-cli-base/                       # MMIX assembly CLI template
│   └── ai-docs/                             # AI knowledge base template (adds docs/ to a project)
├── tests/
│   ├── run-tests.sh                         # Unified test entry point
│   ├── game_violations.py                   # Shared game fixture checks and restoration
│   ├── test_godot_cpp.py                    # Godot baseline and violation runner
│   ├── test_unreal_cpp.py                   # Unreal Engine baseline and violation runner
│   ├── test_raspberry_pi_cpp.py              # Linux ARM64 container runner and render contracts
│   ├── lib/                                 # Shared test helpers and runner logic
│   │   ├── helpers.sh
│   │   └── runner.sh
│   └── languages/                           # Per-language template config + prerequisites
│       ├── python-cli-base.sh
│       ├── python-colab-base.sh
│       ├── java-cli-base.sh
│       ├── go-cli-base.sh
│       ├── elixir-otp-base.sh
│       ├── cpp-cli-base.sh
│       ├── cpp-3dgame-base.sh
│       ├── rust-cli-base.sh
│       ├── blood-cli-base.sh
│       ├── mojo-cli-base.sh
│       ├── rattle-cli-base.sh
│       ├── kotlin-cli-base.sh
│       ├── scala-cli-base.sh
│       ├── clojure-cli-base.sh
│       ├── react-vite-typescript-base.sh
│       ├── mcp-server-typescript-base.sh
│       ├── node-typescript-cli-base.sh
│       ├── shellscripts-base.sh
│       ├── arm64-macos-cli-base.sh
│       ├── switftmac.sh
│       └── mmix-cli-base.sh
├── violations/                              # Violation overlays used to force CI failures
│   ├── python-cli-base/
│   ├── python-colab-base/
│   ├── java-cli-base/
│   ├── go-cli-base/
│   ├── elixir-otp-base/
│   ├── cpp-cli-base/
│   ├── cpp-3dgame-base/
│   ├── godot-cpp-3dgame-base/
│   ├── unreal-cpp-3dgame-base/
│   ├── raspberry-pi-cpp-base/
│   ├── rust-cli-base/
│   ├── blood-cli-base/
│   ├── mojo-cli-base/
│   ├── rattle-cli-base/
│   ├── kotlin-cli-base/
│   ├── scala-cli-base/
│   ├── clojure-cli-base/
│   ├── react-vite-typescript-base/
│   ├── mcp-server-typescript-base/
│   ├── node-typescript-cli-base/
│   ├── shellscripts-base/
│   ├── arm64-macos-cli-base/
│   └── switftmac/
├── config/                                  # Shared validation configs (semgrep, codespell)
├── docs/                                    # Documentation
├── justfile                                 # Quick setup commands
├── AGENTS.md                                # Guidance for AI agents
└── README.md                                # This file
```

## Contributing

Contributions are welcome! When adding features or fixes:

1. Add tests in `tests/` directory
2. Run `just test` to verify the template works correctly
3. Update documentation as needed
4. Follow the patterns established in the existing template
