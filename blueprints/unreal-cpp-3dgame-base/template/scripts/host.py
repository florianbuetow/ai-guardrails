"""Resolve the pinned installation without changing machine-wide engine settings."""

import json
import os
import platform
import shutil
import subprocess
import tempfile
from pathlib import Path

VERSION = (5, 9, 0)
SYSTEM = platform.system()
TARGET = {"Darwin": "Mac", "Windows": "Win64", "Linux": "Linux"}[SYSTEM]


def installations():
    if SYSTEM == "Darwin":
        yield Path("/Users/Shared/Epic Games/UE_5.9")
        registry = Path.home() / "Library/Application Support/com.epicgames.eglv2/installations.jsonl"
        if registry.is_file():
            records = {}
            for line in registry.read_text().splitlines():
                item = json.loads(line)
                if item.get("artifactId") == "UE_5.9":
                    records[item["installationId"]] = item
            for item in records.values():
                if item["complete"]:
                    yield Path(item["dir"])
    elif SYSTEM == "Windows":
        yield Path(os.environ["ProgramFiles"]) / "Epic Games/UE_5.9"
    else:
        yield Path("/opt/UE_5.9")


def resolve_root():
    explicit = "UE_ROOT" in os.environ
    roots = [Path(os.environ["UE_ROOT"])] if explicit else installations()
    matches = set()
    for root in roots:
        version = root / "Engine/Build/Build.version"
        if not version.is_file() and not explicit:
            continue
        if not root.is_absolute() or not version.is_file():
            raise ValueError(f"Set UE_ROOT to the absolute Unreal Engine 5.9.0 installation containing {version}")
        info = json.loads(version.read_text(encoding="utf-8-sig"))
        actual = tuple(info[key] for key in ("MajorVersion", "MinorVersion", "PatchVersion"))
        if actual != VERSION:
            raise ValueError(f"{root} has {actual}, require Unreal Engine 5.9.0. Set UE_ROOT explicitly.")
        print(f"Unreal Engine 5.9.0 CL {info['Changelist']} at {root}", flush=True)
        matches.add(root.resolve())
    if len(matches) != 1:
        raise ValueError(f"Found {len(matches)} installations. Set UE_ROOT to one Unreal Engine 5.9.0 folder.")
    return matches.pop()


def metal(install: bool):
    with tempfile.TemporaryDirectory() as folder:
        source = Path(folder) / "probe.metal"
        source.write_text("#include <metal_stdlib>\nkernel void probe() {}\n")
        obj = source.with_suffix(".air")
        lib = source.with_suffix(".metallib")
        tools = ["xcrun", "--sdk", "macosx"]
        try:
            subprocess.run([*tools, "metal", "-c", source, "-o", obj], check=True,
                           stderr=subprocess.PIPE, text=True)
        except subprocess.CalledProcessError as error:
            print(error.stderr)
            if "missing Metal Toolchain" not in error.stderr or not install:
                raise
            subprocess.run(["xcodebuild", "-downloadComponent", "MetalToolchain"], check=True)
            return metal(False)
        subprocess.run([*tools, "metallib", obj, "-o", lib], check=True)
        if not lib.stat().st_size:
            raise ValueError("Metal failed to link the probe. Check Xcode Settings → Components.")


def check():
    arch = platform.machine().lower()
    if arch not in ({"arm64"} if SYSTEM == "Darwin" else {"amd64", "x86_64"}):
        raise ValueError(f"Unsupported hardware {SYSTEM} {arch}")
    print(SYSTEM, platform.release(), arch)
    if shutil.disk_usage(".").free < 10 * 1024**3:
        raise ValueError("Free at least 10 GiB on the project volume before building.")
    for tool in ("git", "git-lfs", "clang-format", "clang-tidy", "semgrep", "gitleaks",
                 "codespell", "shellcheck", "shfmt"):
        if not shutil.which(tool):
            raise ValueError(f"Install {tool} and add it to PATH (see README.md).")
    if SYSTEM == "Darwin":
        subprocess.run(["xcodebuild", "-version"], check=True)
        subprocess.run(["xcrun", "--sdk", "macosx", "--show-sdk-version"], check=True)
        subprocess.run(["xcrun", "clang++", "--version"], check=True)
    elif SYSTEM == "Windows":
        subprocess.run(["where", "cl.exe"], check=True)
        subprocess.run(["where", "rc.exe"], check=True)
    else:
        subprocess.run(["clang++", "--version"], check=True)
