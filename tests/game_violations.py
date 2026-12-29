"""Validate, inject and restore game blueprint violation fixtures."""

from __future__ import annotations

from contextlib import ExitStack
from dataclasses import dataclass
from pathlib import Path
import shutil
import subprocess
import tempfile


@dataclass(frozen=True)
class Violation:
    directory: Path
    recipe: str
    expected: str
    overlays: tuple[Path, ...]


def fixture_text(path: Path) -> str:
    lines = path.read_text(encoding="utf-8").splitlines()
    if len(lines) != 1 or not lines[0].strip():
        raise ValueError(f"Expected one nonempty line in {path}")
    return lines[0].strip()


def inspect_violations(project: Path, fixtures: Path) -> list[Violation]:
    recipes = subprocess.run(
        ["just", "--summary"], cwd=project, check=True, capture_output=True, text=True,
    ).stdout.split()
    violations = []
    for directory in sorted(path for path in fixtures.iterdir() if path.is_dir()):
        recipe = fixture_text(directory / "check")
        if recipe not in recipes:
            raise ValueError(f"{directory.name} references missing recipe {recipe}")
        expected = fixture_text(directory / "expected")
        overlays = tuple(
            path.relative_to(directory)
            for path in sorted(directory.rglob("*"))
            if path.is_file() and path.relative_to(directory) not in {Path("check"), Path("expected")}
        )
        if not overlays:
            raise ValueError(f"{directory.name} contains no overlay files")
        violations.append(Violation(directory, recipe, expected, overlays))
    if not violations:
        raise ValueError(f"No violation fixtures in {fixtures}")
    return violations


def run_violation(project: Path, violation: Violation) -> None:
    with tempfile.TemporaryDirectory(prefix="game-violation-") as backup, ExitStack() as restore:
        for relative in violation.overlays:
            target = project / relative
            missing_parents = []
            parent = target.parent
            while not parent.exists():
                missing_parents.append(parent)
                parent = parent.parent
            for parent in reversed(missing_parents):
                parent.mkdir()
                restore.callback(parent.rmdir)
            if target.exists():
                original = Path(backup) / relative
                original.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(target, original)
                restore.callback(shutil.copy2, original, target)
            else:
                restore.callback(target.unlink, missing_ok=True)
            shutil.copy2(violation.directory / relative, target)

        result = subprocess.run(
            ["just", violation.recipe], cwd=project, stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT, encoding="utf-8", errors="replace", check=False,
        )
        print(result.stdout, end="", flush=True)
        if result.returncode == 0:
            raise ValueError(f"{violation.directory.name} passed just {violation.recipe}")
        if violation.expected not in result.stdout:
            raise ValueError(f"{violation.directory.name} did not report {violation.expected!r}")
    print(f"Detected {violation.directory.name}", flush=True)
