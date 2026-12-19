# Rattle CLI Base Template

Copier template for verified CLI applications in [Rattle](https://github.com/anthropics/rattle), Anthropic's Rust-like language whose compiler proves each function's contract down to the x86-64 executable. Rattle is a research preview: not security audited, with known holes, and not for production.

## Requirements

Rattle runs only on x86-64 Linux with AVX2. `just init` clones the pinned Rattle commit (`3237c14`, set in `scripts/rattle.sh`) into `vendor/rattle` and bootstraps the compiler, which takes four to six hours with 32 GiB of memory. `just container-ci` runs the same pipeline in the linux/amd64 image from `docker/Dockerfile`.

## Validation Tools

| Recipe | Tool | Purpose |
|---|---|---|
| `code-format`, `code-style` | Rattle formatter | Formats `.rt` files; its output is checked against a proved specification |
| `code-typecheck` | `bazel build --output_groups=code` | Type and borrow checks every crate without proofs |
| `code-security` | Semgrep | Rejects `extern` blocks, `cc_deps`/`rust_deps`, inline assembly and `--unproved` builds |
| `code-spell` | codespell | Catches typos in code and documentation |
| `code-semgrep` | Semgrep | Rust template rules ported to Rattle, plus plain Rattle in `lib/` |
| `code-proof-integrity` | Semgrep | Rejects `proved = False`, `unproved`, `axioms`, `proves_on_build = False`, AnTT `axiom`, `?` holes and `#[rattlefmt::skip]` |
| `code-audit` | git | Verifies `vendor/rattle` is the pinned, unmodified commit |
| `proof-check` | `bazel build //...` | Proves every crate, its `#[test]` functions and the executable |
| `test` | `bazel test`, shell | Runs `#[test]` functions and compares the CLI's output |
| `proof-dev` | `NAME.dev` | Incremental proof loop that prints open goals (not part of CI) |

There is no coverage or dependency-hygiene step: Rattle has no coverage tool or package registry, so neither is faked.

## Template Structure

```
blueprints/rattle-cli-base/
├── copier.yml
├── README.md
└── template/
    ├── MODULE.bazel.template      # bazel_dep on rattle, local_path_override to vendor/rattle/rattle
    ├── .bazelversion, .bazelrc
    ├── justfile.template
    ├── AGENTS.md.template, README.md.template
    ├── lib/                       # Verified library: src/ (contracts, #[test]s), specs/, proofs/
    ├── app/                       # CLI entry point in the Rust dialect
    ├── tests/expected-output.txt
    ├── scripts/rattle.sh          # Toolchain pin, fetch, verify, bootstrap, formatter
    ├── docker/Dockerfile          # linux/amd64 CI image with pinned tools
    └── config/                    # semgrep/, semgrep-security/, semgrep-proofs/, codespell/
```

The starter `max` contract and its proof come from Rattle's own proved test crate, `rattle/tests/programs/separate/a`.

## Verification Status

Verified on macOS arm64: the render, the four static recipes (`code-spell`, `code-semgrep`, `code-security`, `code-proof-integrity`) and their 23 violations, and `bazel build --nobuild //...` against the pinned Rattle commit, which analyzes all nine generated targets with the real Rattle rules.

Not yet verified: compiling and proving the `.rt` sources, the five toolchain violations (`code-style`, `code-typecheck`, `proof-check`, `test`, `code-audit`) and the baseline `just ci`. These need `just test-rattle-cli-base` on x86-64 Linux with AVX2.

## Testing

- `just test-rattle-cli-base-contracts` renders the template and runs the static guardrails and their violations on any host.
- `just test-rattle-cli-base` runs the baseline `just ci` and every violation, on x86-64 Linux with AVX2.
