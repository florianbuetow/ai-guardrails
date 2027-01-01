"""Violation: importing google.colab inside src/."""

from google.colab import drive


def mount_drive() -> None:
    """Mount Google Drive."""
    drive.mount("/mnt/drive")
