#!/usr/bin/env python3
"""Check an Unreal C++ render or run its host CI and verified violations."""

from __future__ import annotations

import argparse
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile

from game_violations import inspect_violations, run_violation


ROOT = Path(__file__).resolve().parents[1]
SLUG = "unreal-cpp-3dgame-base"
FIXTURES = ROOT / "violations" / SLUG
RECIPES = set("""
    help doctor init build run editor test ci-fast ci benchmark export-debug export-release clean
    code-format code-lint code-compile code-reflection code-analysis code-semgrep code-security
    code-architecture code-blueprints code-assets code-spell code-shell code-dependencies
""".split())
UNRENDERED = re.compile(r"{{-?\s*(?:game_id|project_name|project_description)\b|{[%#]")


def create(project: Path) -> None:
    subprocess.run(["just", "create", SLUG, str(project)], cwd=ROOT, check=True)


def inspect_project(project: Path) -> None:
    identifier = "".join(word[0].upper() + word[1:] for word in project.name.replace("-", " ").split())
    descriptor = project / f"{identifier}.uproject"
    if list(project.glob("*.uproject")) != [descriptor]:
        raise ValueError(f"Expected a single project descriptor at {descriptor}")
    data = json.loads(descriptor.read_text(encoding="utf-8"))
    if data["EngineAssociation"] != "5.9" or not any(
        module["Name"] == "CubeRuntime" and module["Type"] == "Runtime" for module in data["Modules"]
    ):
        raise ValueError(f"Incorrect engine or runtime module in {descriptor}")
    for suffix, kind in (("", "Game"), ("Editor", "Editor")):
        name = identifier + suffix
        target = project / "Source" / f"{name}.Target.cs"
        contents = target.read_text(encoding="utf-8")
        for marker in (f"class {name}Target", f"TargetType.{kind}", 'ExtraModuleNames.Add("CubeRuntime")'):
            if marker not in contents:
                raise ValueError(f"{target} does not declare {marker}")
    config = (project / "Config/DefaultEngine.ini").read_text(encoding="utf-8").splitlines()
    for setting in ("GameDefaultMap=/Game/Maps/Cube", "EditorStartupMap=/Game/Maps/Cube",
                    "GlobalDefaultGameMode=/Script/CubeRuntime.CubeGameMode"):
        if setting not in config:
            raise ValueError(f"Missing Unreal setting {setting}")
    packaging = (project / "Config/DefaultGame.ini").read_text(encoding="utf-8").splitlines()
    if f"ProjectName={identifier}" not in packaging or '+MapsToCook=(FilePath="/Game/Maps/Cube")' not in packaging:
        raise ValueError(f"Incorrect project name or packaging map in {project}")
    required = (
        "justfile", ".gitignore", ".gitattributes", "AGENTS.md", "README.md",
        "Config/DefaultGame.ini", "Config/DefaultInput.ini", "Source/CubeRuntime/CubeRuntime.Build.cs",
        "Source/CubeRuntime/CubeActor.cpp", "scripts/unreal_project.py", "scripts/host.py", "guardrails/check.py",
    )
    for relative in required:
        if not (project / relative).is_file():
            raise ValueError(f"Missing {relative}")
    if not any((project / "Source/CubeRuntime/Tests").rglob("*.cpp")):
        raise ValueError("Missing Unreal automation tests")
    recipes = subprocess.run(
        ["just", "--summary"], cwd=project, check=True, capture_output=True, text=True,
    ).stdout.split()
    missing = RECIPES.difference(recipes)
    if missing:
        raise ValueError(f"Missing Just recipes: {sorted(missing)}")


def inspect_render(project: Path) -> None:
    for path in project.rglob("*"):
        relative = path.relative_to(project)
        if ".git" in relative.parts:
            continue
        if relative == Path("template") or any(marker in str(relative) for marker in (".template", ".jinja", "{{", "{%", "{#")):
            raise ValueError(f"Unrendered path {relative}")
        if path.is_dir():
            if not any(path.iterdir()):
                raise ValueError(f"Empty directory {relative}")
            continue
        if path.suffix == ".uproject" and path.parent != project:
            raise ValueError(f"Nested project {relative}")
        if path.suffix == ".sh" and not os.access(path, os.X_OK):
            raise ValueError(f"Non-executable shell script {relative}")
        if UNRENDERED.search(path.read_text(encoding="utf-8")):
            raise ValueError(f"Unrendered template syntax in {relative}")


def check_names(workspace: Path) -> None:
    spaced = workspace / "My Game"
    create(spaced)
    inspect_project(spaced)
    inspect_render(spaced)
    for name in ("9invalid", "Cube-Runtime", "two--words", "a" * 33):
        result = subprocess.run(
            ["just", "create", SLUG, str(workspace / name)], cwd=ROOT,
            stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, check=False,
        )
        if result.returncode == 0 or "non-reserved game name" not in result.stdout:
            raise ValueError(f"Expected a project name validation error for {name}: {result.stdout}")


def check_project(project: Path, args: argparse.Namespace) -> None:
    inspect_project(project)
    if args.generated_project is None:
        inspect_render(project)
    violations = [] if args.baseline else inspect_violations(project, FIXTURES)
    if args.contracts:
        subprocess.run(
            [sys.executable, "-B", str(ROOT / "tests/unreal_host_contracts.py")], cwd=project, check=True,
        )
        return
    subprocess.run(["just", "init"], cwd=project, check=True)
    level = project / "Content/Maps/Cube.umap"
    if not level.is_file() or level.stat().st_size == 0:
        raise ValueError(f"Initialization did not create an editable level at {level}")
    subprocess.run(["just", "ci"], cwd=project, check=True)
    for violation in violations:
        run_violation(project, violation)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--baseline", action="store_true", help="Run generated init and CI only")
    mode.add_argument("--contracts", action="store_true", help="Check rendering and fixtures without Unreal")
    parser.add_argument("--generated-project", type=Path, help="Reuse a project created with just create")
    args = parser.parse_args()
    try:
        with tempfile.TemporaryDirectory(prefix="unreal-cpp-") as directory:
            workspace = Path(directory).resolve()
            if args.generated_project is None:
                project = workspace / "my-game"
                create(project)
            else:
                project = args.generated_project.resolve()
            check_project(project, args)
            if args.contracts:
                check_names(workspace)
    except (OSError, KeyError, ValueError, subprocess.CalledProcessError) as error:
        print(f"{SLUG}: {error}", file=sys.stderr)
        return 1
    print(f"{SLUG} validation passed")
    return 0


if __name__ == "__main__":
    sys.exit(main())
