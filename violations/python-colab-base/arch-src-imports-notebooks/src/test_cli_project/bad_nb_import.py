"""Violation: core package module importing from notebooks/."""

from notebooks.explore import run_exploration


def trigger_import() -> str:
    """Reference the imported notebook symbol."""
    return run_exploration.__name__
