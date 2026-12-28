#!/usr/bin/env python3
"""Render and validate the Godot C++ blueprint on the host platform."""

from __future__ import annotations

import argparse
from contextlib import ExitStack
from dataclasses import dataclass
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile


REPO_ROOT = Path(__file__).resolve().parents[1]
SLUG = "godot-cpp-3dgame-base"
BLUEPRINT = REPO_ROOT / "blueprints" / SLUG
VIOLATIONS = REPO_ROOT / "violations" / SLUG
UNRENDERED = re.compile(r"{{-?\s*(?:project_name|project_description|coverage_threshold)\b|{[%#]")


@dataclass(frozen=True)
class Violation:
    directory: Path
    recipe: str
    expected: str
    overlays: tuple[Path, ...]


def render(project: Path) -> None:
    subprocess.run(
        ["copier", "copy", "--trust", "--defaults", "--data", "project_name=playground",
         str(BLUEPRINT), str(project)],
        cwd=REPO_ROOT,
        check=True,
    )


def inspect_tree(project: Path) -> None:
    required = (
        "justfile",
        "CMakeLists.txt",
        "CMakePresets.json",
        "game/project.godot",
        "game/main.tscn",
        "game/export_presets.cfg",
        "game/bin/playground.gdextension",
    )
    for relative in required:
        path = project / relative
        if not path.is_file():
            raise ValueError(f"Missing generated file {relative}")
        if UNRENDERED.search(path.read_text(encoding="utf-8")):
            raise ValueError(f"Unrendered Copier syntax in {relative}")
    if len(list((project / "game/bin").glob("*.gdextension"))) != 1:
        raise ValueError("Expected one generated GDExtension descriptor in game/bin")
    if len([path for path in project.rglob("project.godot") if ".git" not in path.parts]) != 1:
        raise ValueError("Expected one generated Godot project")
    for path in project.rglob("*"):
        relative = path.relative_to(project)
        if ".git" in relative.parts:
            continue
        if any(marker in str(relative) for marker in (".template", ".jinja", "{{", "{%", "{#")):
            raise ValueError(f"Unrendered template path {relative}")
        if relative == Path("template"):
            raise ValueError("Unexpected nested template directory")
        if path.is_dir() and not any(path.iterdir()):
            raise ValueError(f"Empty generated directory {relative}")


def fixture_text(path: Path) -> str:
    lines = path.read_text(encoding="utf-8").splitlines()
    if len(lines) != 1 or not lines[0].strip():
        raise ValueError(f"Expected one nonempty line in {path}")
    return lines[0].strip()


def inspect_violations(project: Path) -> list[Violation]:
    recipes = subprocess.run(
        ["just", "--summary"], cwd=project, check=True, capture_output=True, text=True,
    ).stdout.split()
    violations = []
    for directory in sorted(path for path in VIOLATIONS.iterdir() if path.is_dir()):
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
        raise ValueError(f"No violation fixtures in {VIOLATIONS}")
    return violations


def run_violation(project: Path, violation: Violation) -> None:
    with tempfile.TemporaryDirectory(prefix="godot-violation-") as backup, ExitStack() as restore:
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


def validate(project: Path, *, baseline: bool, contracts: bool) -> None:
    inspect_tree(project)
    violations = [] if baseline else inspect_violations(project)
    if contracts:
        return
    subprocess.run(["just", "init"], cwd=project, check=True)
    subprocess.run(["just", "ci"], cwd=project, check=True)
    for violation in violations:
        run_violation(project, violation)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--baseline", action="store_true", help="Run generated CI only")
    mode.add_argument("--contracts", action="store_true", help="Validate rendered paths and fixture declarations")
    parser.add_argument("--generated-project", type=Path, help="Use a fresh project already rendered by just create")
    args = parser.parse_args()
    try:
        if args.generated_project is not None:
            validate(args.generated_project.resolve(), baseline=args.baseline, contracts=args.contracts)
        else:
            with tempfile.TemporaryDirectory(prefix="godot-cpp-") as workspace:
                project = Path(workspace) / "playground"
                render(project)
                validate(project, baseline=args.baseline, contracts=args.contracts)
    except (OSError, ValueError, subprocess.CalledProcessError) as error:
        print(f"{SLUG}: {error}", file=sys.stderr)
        return 1
    print(f"{SLUG} validation passed")
    return 0


if __name__ == "__main__":
    sys.exit(main())
