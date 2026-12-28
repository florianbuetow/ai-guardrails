"""Run required quality gates from the generated project root."""

import argparse
import configparser
import json
from pathlib import Path
import platform
import re
import shlex
import shutil
import subprocess
import sys
import tempfile


CPP_SUFFIXES = {".cpp", ".cc", ".cxx", ".h", ".hpp", ".hh", ".hxx"}
SOURCE_SUFFIXES = {".cpp", ".cc", ".cxx"}
GODOT_SUFFIXES = {".godot", ".tscn", ".tres", ".gdshader", ".gdshaderinc", ".gdextension", ".gd"}
LAYERS = {
    "domain": {"domain"},
    "application": {"application", "domain"},
    "infrastructure": {"infrastructure", "application", "domain"},
    "godot": {"godot", "infrastructure", "application", "domain"},
}
LOCAL_INCLUDE = re.compile(r'^\s*#\s*include\s+[<"]([^>"]+)[>"]', re.MULTILINE)
UNPARSED_INCLUDE = re.compile(r'^\s*#\s*(?:include|include_next)\b(?!\s+[<"])', re.MULTILINE)
RES_URI = re.compile(r'"(res://[^"\r\n]+)"')
LIBRARIES = {
    "macos.debug": "libplayground.macos.debug.dylib",
    "macos.release": "libplayground.macos.release.dylib",
    "linux.debug.x86_64": "libplayground.linux.debug.x86_64.so",
    "linux.release.x86_64": "libplayground.linux.release.x86_64.so",
    "windows.debug.x86_64": "playground.windows.debug.x86_64.dll",
    "windows.release.x86_64": "playground.windows.release.x86_64.dll",
}


def run(*command):
    subprocess.run(command, check=True)


def cpp_files(directory):
    return sorted(path for path in Path(directory).rglob("*") if path.suffix in CPP_SUFFIXES)


def godot_files():
    return sorted(
        path
        for path in Path("game").rglob("*")
        if path.suffix in GODOT_SUFFIXES
        and not {".godot", ".git"}.intersection(path.parts)
    )


def format_cpp(check):
    options = ["--dry-run", "--Werror"] if check else ["-i"]
    run("clang-format", *options, *cpp_files("src"), *cpp_files("tests"))


def native_compiler_arguments(arguments):
    # Clang's analysis tool accepts only one compiler job per translation unit.
    result = []
    remaining = iter(arguments)
    seen_architecture = False
    for argument in remaining:
        if argument != "-arch":
            result.append(argument)
            continue
        if not next(remaining, ""):
            raise ValueError("Missing architecture in compile_commands.json")
        if not seen_architecture:
            result.extend(("-arch", platform.machine()))
            seen_architecture = True
    return result


def lint_cpp():
    database = Path("build/debug/compile_commands.json")
    if not database.is_file():
        raise ValueError("Missing build/debug/compile_commands.json. Configure the debug build first.")
    translation_units = {
        path.resolve()
        for path in cpp_files("src") + cpp_files("tests")
        if path.suffix in SOURCE_SUFFIXES
    }
    if not translation_units:
        raise ValueError("No project C++ translation units found.")
    commands = []
    covered = set()
    for entry in json.loads(database.read_text(encoding="utf-8")):
        path = (Path(entry["directory"]) / entry["file"]).resolve()
        if path not in translation_units:
            continue
        if sys.platform == "darwin":
            arguments = entry.pop("arguments") if "arguments" in entry else shlex.split(entry.pop("command"))
            entry["arguments"] = native_compiler_arguments(arguments)
            entry.pop("command", None)
        commands.append(entry)
        covered.add(path)
    if translation_units != covered:
        missing = ", ".join(str(path) for path in sorted(translation_units - covered))
        raise ValueError(f"No compile commands for {missing}. Reconfigure the debug build.")

    with tempfile.TemporaryDirectory(prefix="playground-clang-tidy-") as directory:
        (Path(directory) / database.name).write_text(json.dumps(commands), encoding="utf-8")
        run(
            "clang-tidy", "-p", directory,
            r"--header-filter=(^|[/\\])(src|tests)[/\\]",
            r"--exclude-header-filter=(^|[/\\])(\.tools|build)[/\\]",
            *sorted(translation_units),
        )


def cppcheck():
    files = cpp_files("src/domain") + cpp_files("src/application")
    if not files:
        raise ValueError("No engine-independent C++ files found.")
    run("cppcheck", "--enable=warning,style,performance,portability",
        "--error-exitcode=1", "--std=c++23", "-Isrc", *files)


def semgrep():
    run(
        "semgrep", "scan", "--config", "config/semgrep", "--error", "--strict",
        "--disable-nosem", "--metrics=off", "--disable-version-check", "--no-git-ignore",
        *cpp_files("src"), *cpp_files("tests"), *godot_files(),
    )


def architecture():
    sources = cpp_files("src")
    if not sources:
        raise ValueError("No project C++ sources found.")
    source_root = Path("src").resolve()
    for path in sources:
        layer = path.parts[1]
        if len(path.parts) < 3 or layer not in LAYERS:
            raise ValueError(f"{path}: C++ source must be in domain, application, infrastructure, or godot")
        source = path.read_text(encoding="utf-8")
        if UNPARSED_INCLUDE.search(source):
            raise ValueError(f"{path}: use a literal C++ include path")
        for include in LOCAL_INCLUDE.findall(source):
            if layer != "godot" and "godot_cpp" in Path(include).parts:
                raise ValueError(f"{path}: {layer} cannot include Godot headers ({include})")
            for base in (path.parent, source_root):
                target = (base / include).resolve()
                if target.is_file():
                    if not target.is_relative_to(source_root):
                        raise ValueError(f"{path}: include is outside src ({include})")
                    target_layer = target.relative_to(source_root).parts[0]
                    if target_layer not in LAYERS[layer]:
                        raise ValueError(f"{path}: {layer} cannot include {target_layer} ({include})")
                    break


def security():
    # Copy project inputs so the scanner excludes generated binaries, imports, and vendor files.
    with tempfile.TemporaryDirectory(prefix="playground-gitleaks-") as directory:
        root = Path(directory)
        files = cpp_files("src") + cpp_files("tests") + godot_files()
        files += sorted(Path("scripts").glob("*.py"))
        files += [Path(name) for name in ("CMakeLists.txt", "CMakePresets.json", "justfile")]
        for path in files:
            destination = root / path
            destination.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(path, destination)
        run("gitleaks", "dir", "--no-banner", "--verbose", "--redact", "--exit-code=1", root)


def spelling():
    run("codespell", "src", "tests", "scripts", "README.md", "AGENTS.md", *godot_files())


def read_godot_config(path):
    parser = configparser.ConfigParser(interpolation=None)
    parser.optionxform = str
    parser.read_string(path.read_text(encoding="utf-8"), source=str(path))
    return parser


def require_resource(uri, source, suffixes=None):
    if not uri.startswith("res://"):
        raise ValueError(f"{source}: expected a res:// resource, got {uri}")
    root = Path("game").resolve()
    destination = (root / uri.removeprefix("res://")).resolve()
    if not destination.is_relative_to(root) or not destination.is_file():
        raise ValueError(f"{source}: missing or invalid Godot resource {uri}")
    if suffixes is not None and destination.suffix not in suffixes:
        raise ValueError(f"{source}: invalid resource file type for {uri}")
    return destination


def godot():
    project = Path("game/project.godot")
    content = project.read_text(encoding="utf-8")
    main_scene = re.search(r'^run/main_scene\s*=\s*"([^"]+)"\s*$', content, re.MULTILINE)
    if main_scene is None:
        raise ValueError(f"{project}: missing run/main_scene")
    require_resource(main_scene[1], project, {".tscn", ".scn"})

    manifest = Path("game/bin/playground.gdextension")
    extension = read_godot_config(manifest)
    if extension["configuration"]["compatibility_minimum"] != '"4.8"':
        raise ValueError(f"{manifest}: compatibility_minimum must be 4.8")
    if extension["configuration"]["entry_symbol"] != '"playground_init"':
        raise ValueError(f"{manifest}: entry_symbol must be playground_init")
    libraries = extension["libraries"]
    expected = {key: f'"res://bin/{filename}"' for key, filename in LIBRARIES.items()}
    if dict(libraries) != expected:
        raise ValueError(f"{manifest}: incorrect GDExtension library mappings")

    for path in godot_files():
        if path == manifest:
            continue
        content = path.read_text(encoding="utf-8")
        if path.suffix == ".tscn" and (
            not content.startswith("[gd_scene ") or not re.search(r"^\[node ", content, re.MULTILINE)
        ):
            raise ValueError(f"{path}: expected a Godot scene header and a root node")
        for uri in RES_URI.findall(content):
            require_resource(uri, path)


def main():
    checks = {
        "code-format-check": lambda: format_cpp(check=True),
        "code-format": lambda: format_cpp(check=False),
        "code-lint": lint_cpp,
        "code-cppcheck": cppcheck,
        "code-semgrep": semgrep,
        "code-architecture": architecture,
        "code-security": security,
        "code-spelling": spelling,
        "code-godot": godot,
    }
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("recipe", choices=checks)
    args = parser.parse_args()
    try:
        checks[args.recipe]()
    except (OSError, ValueError, KeyError, configparser.Error, subprocess.CalledProcessError) as error:
        print(f"{args.recipe}: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
