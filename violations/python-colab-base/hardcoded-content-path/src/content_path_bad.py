"""Violation: hardcoded /content/... Colab path in src/."""

from pathlib import Path


def get_dataset_path() -> Path:
    """Return a hardcoded Colab path."""
    return Path("/content/dataset/train.csv")
