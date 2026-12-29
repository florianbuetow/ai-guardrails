"""Run from a rendered project to check its tooling without an Unreal installation."""

from __future__ import annotations

from importlib import import_module
import json
import os
import plistlib
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch


sys.path.insert(0, str(Path.cwd() / "scripts"))
host = import_module("host")


def fake_install(directory: Path, patch_version: int) -> Path:
    version = directory / "Engine/Build/Build.version"
    version.parent.mkdir(parents=True)
    version.write_text(json.dumps({
        "MajorVersion": 5, "MinorVersion": 9, "PatchVersion": patch_version, "Changelist": 1,
    }), encoding="utf-8")
    return directory


class EngineSelection(unittest.TestCase):
    def test_explicit_engine_is_authoritative(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory).resolve()
            correct = fake_install(root / "Shared Engine", 0)
            wrong = fake_install(root / "Other", 1)
            with patch.object(host, "installations", return_value=[correct]) as candidates:
                for path in (wrong, root / "Absent", Path("relative")):
                    with self.subTest(path=path), patch.dict(os.environ, UE_ROOT=str(path)):
                        with self.assertRaises(ValueError):
                            host.resolve_root()
                with patch.dict(os.environ, UE_ROOT=str(correct)):
                    self.assertEqual(host.resolve_root(), correct)
                candidates.assert_not_called()

    def test_discovery_requires_a_unique_installation(self):
        with tempfile.TemporaryDirectory() as directory, patch.dict(os.environ, clear=True):
            root = Path(directory).resolve()
            first = fake_install(root / "One", 0)
            second = fake_install(root / "Two", 0)
            for paths in ([], [first, second]):
                with self.subTest(paths=paths), patch.object(host, "installations", return_value=paths):
                    with self.assertRaises(ValueError):
                        host.resolve_root()
            with patch.object(host, "installations", return_value=[first, first]):
                self.assertEqual(host.resolve_root(), first)


class MetalProbe(unittest.TestCase):
    def setUp(self):
        self.commands = []
        self.failure = None
        self.download_succeeds = True
        self.repaired = True
        self.empty_output = False

    def run_command(self, command, *, check, **kwargs):
        self.assertTrue(check)
        if command == ["xcodebuild", "-downloadComponent", "MetalToolchain"]:
            self.commands.append("install")
            if not self.download_succeeds:
                raise subprocess.CalledProcessError(1, command)
            if self.repaired:
                self.failure = None
            return
        self.assertEqual(command[:3], ["xcrun", "--sdk", "macosx"])
        tool = command[3]
        self.commands.append(tool)
        if tool == "metal" and self.failure:
            raise subprocess.CalledProcessError(1, command, stderr=self.failure)
        path = Path(command[command.index("-o") + 1])
        path.write_bytes(b"" if self.empty_output else b"compiled")

    def test_missing_component_installs_once_then_reprobes(self):
        self.failure = "missing Metal Toolchain"
        with patch.object(subprocess, "run", self.run_command):
            host.metal(install=True)
            host.metal(install=True)
        self.assertEqual(self.commands, ["metal", "install", "metal", "metallib", "metal", "metallib"])

    def test_doctor_and_unrelated_failures_never_install(self):
        for install, failure in ((False, "missing Metal Toolchain"), (True, "invalid SDK")):
            with self.subTest(install=install), patch.object(subprocess, "run", self.run_command):
                self.commands.clear()
                self.failure = failure
                with self.assertRaises(subprocess.CalledProcessError):
                    host.metal(install=install)
                self.assertEqual(self.commands, ["metal"])

    def test_failed_install_or_recheck_does_not_retry(self):
        self.failure = "missing Metal Toolchain"
        self.repaired = False
        for installed in (False, True):
            with self.subTest(installed=installed), patch.object(subprocess, "run", self.run_command):
                self.commands.clear()
                self.download_succeeds = installed
                with self.assertRaises(subprocess.CalledProcessError):
                    host.metal(install=True)
                self.assertEqual(self.commands, ["metal", "install"] + (["metal"] if installed else []))

    def test_empty_library_fails(self):
        self.empty_output = True
        with patch.object(subprocess, "run", self.run_command), self.assertRaises(ValueError):
            host.metal(install=True)


class ProjectData(unittest.TestCase):
    def setUp(self):
        self.tool = import_module("unreal_project")
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.root = Path(directory.name).resolve()
        override = patch.object(self.tool, "ROOT", self.root)
        override.start()
        self.addCleanup(override.stop)

    def test_repeated_init_verifies_without_regenerating(self):
        project = object.__new__(self.tool.Project)
        with patch.object(self.tool, "ROOT", self.root), patch.object(self.tool, "run") as run:
            with patch.object(self.tool, "CONTENT", [self.root / "Existing.umap"]):
                level = self.root / "Existing.umap"
                level.write_bytes(bytes.fromhex("c1832a9e") + b"hand edited")
                original = Path.cwd()
                self.addCleanup(os.chdir, original)
                os.chdir(self.root)
                with self.assertRaisesRegex(ValueError, "conflicting"):
                    project.provision()
                (self.root / "Content").mkdir()
                (self.root / "Content/Cube.version").write_text("1")
                with patch.object(project, "assets") as validate:
                    project.provision()
                    validate.assert_called_once()
                run.assert_not_called()
                self.assertTrue(level.read_bytes().endswith(b"hand edited"))

    def test_signed_mac_app_uses_unique_container_paths(self):
        binary = self.root / "dist/Mac/Example.app/Contents/MacOS/Example"
        binary.parent.mkdir(parents=True)
        with (binary.parents[1] / "Info.plist").open("wb") as stream:
            plistlib.dump({"CFBundleIdentifier": "org.example.game"}, stream)
        with patch.object(host, "SYSTEM", "Darwin"), patch.object(Path, "home", return_value=self.root):
            first = self.tool.output_directory(binary, self.root)
            second = self.tool.output_directory(binary, self.root)
            self.assertNotEqual(first, second)
            self.assertEqual(first.parent, self.root / "Library/Containers/org.example.game/Data/tmp")
            self.assertEqual(self.tool.output_directory(self.root / "Editor", self.root), self.root)

    def test_clean_preserves_edits_and_saves(self):
        retained = ["Content/Maps/Cube.umap", "Content/Cube.version", "Config/DefaultEngine.ini",
                    "Saved/SaveGames/BestScore"]
        for relative in retained + ["Binaries/game", "Saved/Cooked/game"]:
            path = self.root / relative
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(b"sample")
        self.tool.clean()
        self.assertFalse((self.root / "Binaries").exists())
        self.assertFalse((self.root / "Saved/Cooked").exists())
        for relative in retained:
            self.assertEqual((self.root / relative).read_bytes(), b"sample")

    def test_report_directories_are_fresh(self):
        previous = self.tool.evidence("automation")
        (previous / "index.json").write_text("stale", encoding="utf-8")
        current = self.tool.evidence("automation")
        self.assertNotEqual(previous, current)
        self.assertFalse((current / "index.json").exists())


class AutomationReport(unittest.TestCase):
    def setUp(self):
        self.validate = import_module("unreal_project").validate_report
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.index = Path(directory.name) / "index.json"
        self.report = {
            "succeeded": 2, "succeededWithWarnings": 0, "failed": 0, "notRun": 0, "inProcess": 0,
            "tests": [
                {"fullTestPath": "CubeRuntime.Spawn", "state": "Success", "errors": 0},
                {"fullTestPath": "CubeRuntime.Rotation", "state": "Success", "errors": 0},
            ],
        }

    def check_report(self):
        self.index.write_text(json.dumps(self.report), encoding="utf-8-sig")
        self.validate(self.index)

    def test_complete_run(self):
        self.check_report()

    def test_report_with_errors_in_successful_case(self):
        self.report["tests"][0]["errors"] = 1
        with self.assertRaises(ValueError):
            self.check_report()

    def test_missing_and_empty_data(self):
        with self.assertRaises((ValueError, FileNotFoundError)):
            self.validate(self.index)
        self.report["tests"] = []
        self.report["succeeded"] = 0
        with self.assertRaises(ValueError):
            self.check_report()

    def test_wrong_test_in_place_of_required_test(self):
        self.report["tests"][0]["fullTestPath"] = "CubeRuntime.Other"
        with self.assertRaises(ValueError):
            self.check_report()

    def test_nonzero_failure_counters_override_passing_cases(self):
        for counter in ("failed", "notRun", "inProcess", "succeededWithWarnings"):
            with self.subTest(counter=counter), patch.dict(self.report, {counter: 1}):
                with self.assertRaises(ValueError):
                    self.check_report()

    def test_skipped_incomplete_and_failed_tests(self):
        for state in ("Skipped", "InProcess", "Fail", "NotRun"):
            with self.subTest(state=state), self.assertRaises(ValueError):
                self.report["tests"][0]["state"] = state
                self.check_report()


if __name__ == "__main__":
    unittest.main()
