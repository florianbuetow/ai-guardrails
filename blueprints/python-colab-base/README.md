# Python + Google Colab Base Template (`python-colab-base`)

A standalone Copier template for local-first Python projects with strict AI guardrails, Jupytext percent-format local notebooks (`notebooks/*.py`), and `google-colab-cli` remote GPU/TPU execution workflows.

## Key Features

- **Full Python guardrail stack** (`uv`, `ruff`, `mypy`, `pyright`, `bandit`, `deptry`, `codespell`, `semgrep`, `pip-audit`, `pytestarch`, `pytest`, deterministic `just score`)
- **Explicit runtime profiles** (`config/local.toml` and `config/colab.toml` selected via `RUNTIME_PROFILE`) — no silent Colab auto-detection or GPU-to-CPU fallback
- **Jupytext `.py` notebooks** in `notebooks/` so every static analyzer checks notebook code natively, with `just code-notebooks` rejecting raw `.ipynb` files in `src/` and `notebooks/`
- **Cross-platform browser picker** (`scripts/open-browser.sh`) detecting installed Safari, Chrome, Firefox, and Edge on macOS, Linux, and Windows for both `just notebook` (local JupyterLab) and `just colab open` (Colab web UI)
- **Colab CLI integration** (`just colab-run` for ephemeral runs and `just colab <cmd>` for persistent sessions) with explicit accelerator validation
