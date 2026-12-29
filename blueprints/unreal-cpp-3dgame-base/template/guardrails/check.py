"""Run project-owned source checks from the generated game root."""

from __future__ import annotations

import argparse
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile


SOURCE = Path("Source")
RUNTIME = SOURCE / "CubeRuntime"
UNITS = {".cpp", ".cc", ".cxx", ".c"}
HEADERS = {".h", ".hpp", ".hh", ".hxx", ".inl"}


def run(*command):
    subprocess.run(command, check=True)


def cpp():
    paths = sorted(path for path in SOURCE.rglob("*") if path.suffix in UNITS | HEADERS)
    if not any(path.suffix in UNITS for path in paths):
        raise ValueError("No project translation units under Source")
    return paths


def ubt(*options):
    project, = Path.cwd().glob("*.uproject")
    platform = {"darwin": "Mac", "linux": "Linux", "win32": "Win64"}[sys.platform]
    batch = Path(os.environ["UE_ROOT"]) / "Engine/Build/BatchFiles"
    build = batch / "Build.bat" if platform == "Win64" else batch / platform / "Build.sh"
    return [build, project.stem + "Editor", platform, "Development", f"-Project={project}",
            "-WaitMutex", *options]


def scope_engine_headers(database, commands):
    # UBT uses -I for both game and SDK headers. Classify just the installed SDK as
    # third-party in clang-tidy's temporary database, leaving actual build flags intact.
    engine = (Path(os.environ["UE_ROOT"]) / "Engine").resolve()
    for index, entry in enumerate(commands):
        source = Path(entry["directory"])
        response = re.search(r'@"([^"]+\.rsp)"', entry["command"])
        if not response:
            raise ValueError(f"Missing UBT response file for {entry['file']}")
        flags = (source / response[1]).read_text(encoding="utf-8-sig")

        def classify(match):
            path = (source / match[1]).resolve()
            return f'-isystem"{match[1]}"' if path.is_relative_to(engine) else match[0]

        target = database.parent / f"{index}.rsp"
        target.write_text(re.sub(r'^-I"([^"]+)"', classify, flags, flags=re.M), encoding="utf-8")
        entry["command"] = entry["command"].replace(response[1], str(target))
    database.write_text(json.dumps(commands), encoding="utf-8")


def lint():
    units = {path.resolve() for path in cpp() if path.suffix in UNITS}
    with tempfile.TemporaryDirectory(prefix="cube-lint-") as directory:
        run(*ubt("-Mode=GenerateClangDatabase", f"-OutputDir={directory}",
                 "-Include=.../Source/CubeRuntime/..."))
        database = Path(directory) / "compile_commands.json"
        commands = json.loads(database.read_text(encoding="utf-8-sig"))
        covered = {Path(entry["file"]).resolve() for entry in commands}
        if missing := units - covered:
            raise ValueError(f"No compile commands for {sorted(missing)}")
        if sys.platform == "darwin":
            scope_engine_headers(database, commands)
        run("clang-tidy", "-p", directory, f"--config-file={Path('guardrails/.clang-tidy').resolve()}",
            f"--header-filter={re.escape(SOURCE.resolve().as_posix())}/", *sorted(units))


def analyze():
    # FileList forces fresh analysis even if the previous UBT run issued warnings and returned zero.
    with tempfile.TemporaryDirectory(prefix="cube-analysis-") as directory:
        targets = Path(directory) / "sources.txt"
        units = [str(path.resolve()) for path in cpp() if path.suffix in UNITS]
        targets.write_text("\n".join(units) + "\n", encoding="utf-8")
        command = ubt("-StaticAnalyzer=Clang", "-StaticAnalyzerProjectOnly", "-DisableUnity",
                      "-NoPCH", f"-FileList={targets}")
        output = subprocess.run(command, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                                text=True, errors="replace")
    print(output.stdout, end="")
    output.check_returncode()
    if re.search(r":\s*warning:.*\[[\w.]+\]", output.stdout):
        raise ValueError("Clang static analysis reported findings")


def architecture():
    descriptor, = Path.cwd().glob("*.uproject")
    modules = json.loads(descriptor.read_text(encoding="utf-8"))["Modules"]
    if not any(m["Name"] == RUNTIME.name and m["Type"] == "Runtime" for m in modules):
        raise ValueError("CubeRuntime must be a Runtime module")
    editor_modules = {"UnrealEd", "LevelEditor", "AssetTools", "BlueprintGraph", "KismetCompiler",
                      "PropertyEditor", "EditorScriptingUtilities", "Blutility"}
    editor_modules.update(m["Name"] for m in modules if m["Type"].startswith("Editor"))
    rules = (RUNTIME / "CubeRuntime.Build.cs").read_text(encoding="utf-8")
    for name in re.findall(r'"([\w.]+)"', rules):
        if name in editor_modules or name.endswith("Editor"):
            raise ValueError(f"Forbidden editor dependency in CubeRuntime: {name}")
    for path in cpp():
        if not path.is_relative_to(RUNTIME):
            raise ValueError(f"Unexpected C++ outside CubeRuntime: {path}")
        for include in re.findall(r'^\s*#\s*include\s*[<"]([^>"]+)', path.read_text(encoding="utf-8"), re.M):
            parts = set(Path(include.replace("\\", "/")).parts)
            if parts & (editor_modules | {"Editor", "Editor.h", "UnrealEd.h", "GEditor.h"}):
                raise ValueError(f"{path}: forbidden editor include {include}")


def semgrep():
    run("semgrep", "scan", "--config", "guardrails/semgrep.yml", "--strict", "--error",
        "--metrics=off", "--disable-version-check", "--disable-nosem", "--no-git-ignore", *cpp())


def owned_files():
    files = [Path(name) for name in ("README.md", "AGENTS.md", "justfile")]
    files.extend(Path(".").glob("*.uproject"))
    for root in ("Source", "Config", "scripts", "guardrails", "tests"):
        files.extend(p for p in Path(root).rglob("*") if p.is_file() and "__pycache__" not in p.parts)
    return files


def security():
    with tempfile.TemporaryDirectory(prefix="cube-secrets-") as directory:
        for path in owned_files():
            destination = Path(directory) / path
            destination.parent.mkdir(exist_ok=True, parents=True)
            shutil.copyfile(path, destination)
        run("gitleaks", "dir", "--redact", "--verbose", "--no-banner", directory)


def main():
    checks = {
        "code-format": lambda: run("clang-format", "--dry-run", "--Werror",
                                   "--style=file:guardrails/.clang-format", *cpp()),
        "code-lint": lint,
        "code-analysis": analyze,
        "code-semgrep": semgrep,
        "code-architecture": architecture,
        "code-security": security,
        "code-spell": lambda: run("codespell", *owned_files()),
        "code-shell": lambda: run("sh", "guardrails/check-shell.sh",
                                  *(p for p in owned_files() if p.suffix == ".sh")),
    }
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("check", choices=checks)
    checks[parser.parse_args().check]()


if __name__ == "__main__":
    try:
        main()
    except (ValueError, KeyError, OSError, subprocess.CalledProcessError) as error:
        sys.exit(f"Guardrail failed: {error}")
