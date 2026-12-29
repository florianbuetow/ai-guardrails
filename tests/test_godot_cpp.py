#!/usr/bin/env python3
"""Render and validate the Godot C++ blueprint on the host platform."""

from __future__ import annotations

import argparse
from pathlib import Path
import re
import subprocess
import sys
import tempfile

from game_violations import inspect_violations, run_violation


REPO_ROOT = Path(__file__).resolve().parents[1]
SLUG = "godot-cpp-3dgame-base"
BLUEPRINT = REPO_ROOT / "blueprints" / SLUG
VIOLATIONS = REPO_ROOT / "violations" / SLUG
UNRENDERED = re.compile(r"{{-?\s*(?:project_name|project_description|coverage_threshold)\b|{[%#]")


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


def validate(project: Path, *, baseline: bool, contracts: bool) -> None:
    inspect_tree(project)
    violations = [] if baseline else inspect_violations(project, VIOLATIONS)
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
