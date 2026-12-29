#!/usr/bin/env python3
"""Check that the Godot violation runner verifies failures and restores overlays."""

from pathlib import Path
import subprocess
import tempfile
import unittest
from unittest.mock import patch

from game_violations import Violation, run_violation


class GodotViolationRunnerTests(unittest.TestCase):
    def test_require_matching_failure_and_restore_overlays(self) -> None:
        scenarios = (
            (1, "expected check diagnostic", None),
            (0, "expected check diagnostic", "passed just code-check"),
            (1, "unrelated command failure", "did not report"),
        )
        for status, output, error in scenarios:
            with self.subTest(status=status, output=output), tempfile.TemporaryDirectory() as workspace:
                root = Path(workspace)
                project = root / "project"
                project.mkdir()
                fixture = root / "violation"
                fixture.mkdir()
                relative_existing = Path("existing.cpp")
                relative_new = Path("nested/new.cpp")
                (project / relative_existing).write_text("baseline", encoding="utf-8")
                (fixture / relative_existing).write_text("violation", encoding="utf-8")
                (fixture / relative_new).parent.mkdir()
                (fixture / relative_new).write_text("new file", encoding="utf-8")
                case = Violation(
                    fixture, "code-check", "expected check diagnostic", (relative_existing, relative_new),
                )

                def inspect_injection(command, **kwargs):
                    self.assertEqual(["just", "code-check"], command)
                    self.assertEqual(project, kwargs["cwd"])
                    self.assertEqual("violation", (project / relative_existing).read_text(encoding="utf-8"))
                    self.assertTrue((project / relative_new).is_file())
                    return subprocess.CompletedProcess(command, status, output)

                with patch("game_violations.subprocess.run", side_effect=inspect_injection):
                    if error is None:
                        run_violation(project, case)
                    else:
                        with self.assertRaisesRegex(ValueError, error):
                            run_violation(project, case)

                self.assertEqual("baseline", (project / relative_existing).read_text(encoding="utf-8"))
                self.assertFalse((project / relative_new).parent.exists())


if __name__ == "__main__":
    unittest.main()
