#!/usr/bin/env python3
"""Render contracts and static guardrail tests for the Rattle blueprint.

These run on any host with copier, just, semgrep and codespell. The checks that need the
Rattle toolchain (formatting, type checking, proofs, tests, toolchain audit) run in the full
suite, `tests/run-tests.sh rattle-cli-base`, which requires x86-64 Linux with AVX2.
"""

from __future__ import annotations

from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import unittest


REPO_ROOT = Path(__file__).resolve().parents[1]
TEMPLATE = REPO_ROOT / "blueprints" / "rattle-cli-base"
VIOLATIONS = REPO_ROOT / "violations" / "rattle-cli-base"
PROJECT_NAME = "test-rattle-project"
CRATE_NAME = "test_rattle_project"
STATIC_RECIPES = ("code-spell", "code-semgrep", "code-security", "code-proof-integrity")
TOOLCHAIN_RECIPES = ("code-style", "code-typecheck", "code-audit", "proof-check", "test")
CI_STEPS = (
    "check",
    "init",
    "code-format",
    "code-style",
    "code-typecheck",
    "code-security",
    "code-spell",
    "code-semgrep",
    "code-proof-integrity",
    "code-audit",
    "proof-check",
    "test",
)


def run(command: list[str], cwd: Path) -> subprocess.CompletedProcess[str]:
    return subprocess.run(command, cwd=cwd, text=True, capture_output=True, check=False)


def require_success(result: subprocess.CompletedProcess[str], command: str) -> None:
    if result.returncode != 0:
        raise AssertionError(f"{command} failed ({result.returncode}):\n{result.stdout}\n{result.stderr}")


def render(destination: Path) -> Path:
    project = destination / PROJECT_NAME
    result = run(
        [
            "copier",
            "copy",
            "--trust",
            "--defaults",
            "--data",
            f"project_name={PROJECT_NAME}",
            "--data",
            f"crate_name={CRATE_NAME}",
            "--data",
            "project_description=Test Rattle CLI application",
            "--data",
            "author_name=Test Author",
            "--data",
            "author_email=test@example.com",
            str(TEMPLATE),
            str(project),
        ],
        REPO_ROOT,
    )
    require_success(result, "copier copy")
    return project


def violation_files(violation: Path) -> list[Path]:
    return sorted(path.relative_to(violation) for path in violation.rglob("*") if path.is_file() and path.name != "check")


class RattleBlueprintTests(unittest.TestCase):
    project: Path
    scratch: Path

    @classmethod
    def setUpClass(cls) -> None:
        cls.scratch = Path(tempfile.mkdtemp())
        cls.project = render(cls.scratch)
        require_success(run(["git", "add", "-A"], cls.project), "git add")
        require_success(run(["git", "-c", "user.name=t", "-c", "user.email=t@example.com", "commit", "-qm", "init", "--no-verify"], cls.project), "git commit")

    @classmethod
    def tearDownClass(cls) -> None:
        shutil.rmtree(cls.scratch)

    def test_render_has_no_template_syntax_or_suffixes(self) -> None:
        for path in self.project.rglob("*"):
            if ".git" in path.relative_to(self.project).parts or not path.is_file():
                continue
            self.assertFalse(path.name.endswith(".template"), path)
            text = path.read_text(encoding="utf-8")
            self.assertIsNone(re.search(r"\{\{|\{%|%\}", text), f"unrendered template syntax in {path}")

    def test_render_has_expected_crate_layout(self) -> None:
        for relative in (
            "MODULE.bazel",
            ".bazelversion",
            ".bazelignore",
            "lib/BUILD.bazel",
            "lib/src/lib.rt",
            "lib/src/tests.rt",
            "lib/specs/Lib.antt",
            "lib/proofs/Lib.antt",
            "app/BUILD.bazel",
            "app/src/main.rt",
            "tests/expected-output.txt",
            "scripts/rattle.sh",
            "scripts/provision-vm.sh",
            "scripts/vm-ci.sh",
            ".git/hooks/pre-commit",
        ):
            self.assertTrue((self.project / relative).is_file(), relative)
        self.assertIn(f"Rattle.{CRATE_NAME}.crate.needs", (self.project / "lib/proofs/Lib.antt").read_text(encoding="utf-8"))
        self.assertIn(f"{CRATE_NAME}::max", (self.project / "app/src/main.rt").read_text(encoding="utf-8"))
        empty = [path for path in self.project.rglob("*") if path.is_dir() and ".git" not in path.parts and not any(path.iterdir())]
        self.assertEqual([], empty)

    def test_ci_runs_every_step_in_order(self) -> None:
        justfile = (self.project / "justfile").read_text(encoding="utf-8")
        ci_body = justfile.split("\nci:\n", 1)[1].split("\n\n", 1)[0]
        self.assertEqual(list(CI_STEPS), re.findall(r"^    just (\S+)$", ci_body, re.MULTILINE))
        quiet_body = justfile.split("\nci-quiet:\n", 1)[1]
        self.assertIn("for step in " + " ".join(CI_STEPS) + "; do", quiet_body)

    def test_check_fails_fast_off_x86_64_linux(self) -> None:
        result = run(["scripts/rattle.sh", "host"], self.project)
        uname = run(["uname", "-sm"], self.project).stdout.split()
        if uname == ["Linux", "x86_64"]:
            self.skipTest("host is x86-64 Linux; the full suite covers it")
        self.assertEqual(1, result.returncode)
        self.assertIn("Rattle runs only on", result.stderr)

    def test_static_recipes_pass_on_clean_project(self) -> None:
        for recipe in STATIC_RECIPES:
            with self.subTest(recipe=recipe):
                require_success(run(["just", recipe], self.project), f"just {recipe}")

    def test_every_violation_targets_an_existing_recipe(self) -> None:
        justfile = (self.project / "justfile").read_text(encoding="utf-8")
        for violation in sorted(path for path in VIOLATIONS.iterdir() if path.is_dir()):
            recipe = (violation / "check").read_text(encoding="utf-8").strip()
            with self.subTest(violation=violation.name):
                self.assertIn(recipe, STATIC_RECIPES + TOOLCHAIN_RECIPES)
                self.assertRegex(justfile, rf"(?m)^{re.escape(recipe)}:")
                self.assertTrue(violation_files(violation), "violation has no overlay files")

    def test_static_violations_are_detected(self) -> None:
        tested = 0
        for violation in sorted(path for path in VIOLATIONS.iterdir() if path.is_dir()):
            recipe = (violation / "check").read_text(encoding="utf-8").strip()
            if recipe not in STATIC_RECIPES:
                continue
            tested += 1
            with self.subTest(violation=violation.name):
                originals: dict[Path, bytes | None] = {}
                for relative in violation_files(violation):
                    target = self.project / relative
                    originals[relative] = target.read_bytes() if target.is_file() else None
                    target.parent.mkdir(parents=True, exist_ok=True)
                    shutil.copyfile(violation / relative, target)
                try:
                    require_success(run(["git", "add", "-A"], self.project), "git add")
                    result = run(["just", recipe], self.project)
                    self.assertNotEqual(0, result.returncode, f"{violation.name} was not detected by just {recipe}:\n{result.stdout}")
                finally:
                    require_success(run(["git", "reset", "-q", "--hard", "HEAD"], self.project), "git reset")
                    require_success(run(["git", "clean", "-qfd"], self.project), "git clean")
        self.assertGreaterEqual(tested, 20)


if __name__ == "__main__":
    unittest.main(verbosity=2)
