"""Drive the installed Unreal tools from the generated project root."""

import json
import os
import plistlib
import shutil
import subprocess
import sys
import tempfile
import uuid
from pathlib import Path

import host

ROOT = Path(__file__).resolve().parents[1]
MAP = "/Game/Maps/Cube"
CONTENT = [Path("Content/Maps/Cube.umap"),
           *(Path(f"Content/Materials/{name}.uasset") for name in ("Amber", "Slate", "Ice"))]
WINDOW = ["-windowed", "-ResX=1280", "-ResY=720"]
AUTOMATED = ["-unattended", "-NoP4", "-nosplash", "-NoSound"]


def run(*args, **kwargs):
    print("+", *args, flush=True)
    subprocess.run(args, check=True, **kwargs)


def validate_report(path: Path):
    report = json.loads(path.read_text(encoding="utf-8-sig"))
    required = {"CubeRuntime.Rotation", "CubeRuntime.Spawn"}
    passed = {test["fullTestPath"] for test in report["tests"] if test["state"] == "Success" and test["errors"] == 0}
    if (not required <= passed or len(passed) != len(report["tests"])
            or report["succeeded"] != len(passed)
            or any(report[key] != 0 for key in ("failed", "notRun", "inProcess", "succeededWithWarnings"))):
        raise ValueError(f"Incomplete or failing automation report {path}")


def evidence(name):
    folder = ROOT / "Saved" / "Verification"
    folder.mkdir(parents=True, exist_ok=True)
    return Path(tempfile.mkdtemp(prefix=name + "-", dir=folder))


def output_directory(binary, destination):
    # A signed Mac app can write only inside its own container. Let macOS
    # create that container on first launch, then collect the named outputs.
    if host.SYSTEM != "Darwin" or not binary.is_relative_to(ROOT / "dist"):
        return destination
    with (binary.parents[1] / "Info.plist").open("rb") as stream:
        identifier = plistlib.load(stream)["CFBundleIdentifier"]
    if not identifier or Path(identifier).name != identifier or identifier == "..":
        raise ValueError("Invalid bundle identifier")
    return Path.home() / "Library/Containers" / identifier / "Data/tmp" / uuid.uuid4().hex


def collect(source, destination, *names):
    if source != destination:
        for name in names:
            shutil.move(source / name, destination / name)


def smoke(*command):
    folder = evidence("smoke")
    output = output_directory(command[0], folder)
    with tempfile.TemporaryDirectory() as working:
        run(*command, *WINDOW, *AUTOMATED, "-CubeSmoke", f"-CubeScreenshot={output / 'frame.png'}",
            f"-abslog={output / 'run.log'}", cwd=working, timeout=1200)
    collect(output, folder, "run.log", "frame.png")
    if "CUBE_SMOKE_PASSED" not in (folder / "run.log").read_text():
        raise ValueError(f"Game smoke check failed in {folder}")
    with (folder / "frame.png").open("rb") as image:
        if image.read(8) != bytes.fromhex("89504e470d0a1a0a"):
            raise ValueError(f"Invalid frame in {folder}")


def clean():
    for name in ("Binaries", "Intermediate", "DerivedDataCache", "dist", "Saved/Cooked",
                 "Saved/StagedBuilds", "Saved/Verification"):
        path = ROOT / name
        if path.resolve() != path or path.is_symlink():
            raise ValueError(f"Refusing unsafe cleanup path {path}")
        if path.exists():
            shutil.rmtree(path)


class Project:
    def __init__(self):
        self.file, = ROOT.glob("*.uproject")
        self.name = self.file.stem
        root = host.resolve_root()
        os.environ["UE_ROOT"] = str(root)
        batch = root / "Engine/Build/BatchFiles"
        binaries = root / "Engine/Binaries"
        windows = host.SYSTEM == "Windows"
        self.ubt = batch / ("Build.bat" if windows else f"{host.TARGET}/Build.sh")
        self.uat = batch / ("RunUAT.bat" if windows else "RunUAT.sh")
        self.editor = binaries / {"Darwin": "Mac/UnrealEditor.app/Contents/MacOS/UnrealEditor",
                                  "Windows": "Win64/UnrealEditor.exe", "Linux": "Linux/UnrealEditor"}[host.SYSTEM]
        for tool in (self.ubt, self.uat, self.editor):
            if not tool.is_file():
                raise ValueError(f"Missing {tool}. Verify Unreal Engine 5.9.0 in the Launcher.")
        self.game = [self.editor, self.file, "-game"]

    def build(self, editor, *flags):
        target = self.name + ("Editor" if editor else "")
        run(self.ubt, target, host.TARGET, "Development", f"-Project={self.file}", "-WaitMutex", *flags)

    def provision(self):
        marker = Path("Content/Cube.version")
        if not marker.exists():
            if any(path.exists() for path in CONTENT):
                raise ValueError("Partial or conflicting starter assets. Restore Content from Git or move conflicts aside.")
            folder = evidence("level")
            log = folder / "generate.log"
            run(self.editor, self.file, "/Engine/Maps/Entry", *AUTOMATED,
                f"-ExecutePythonScript={ROOT / 'scripts/create_level.py'}", f"-abslog={log}", timeout=1800)
            if "CUBE_LEVEL_SAVED" not in log.read_text() or not all(p.is_file() for p in CONTENT):
                raise ValueError(f"Level generation failed. See {log}")
            marker.write_text("1\n")
        self.assets()

    def assets(self):
        if Path("Content/Cube.version").read_text().strip() != "1":
            raise ValueError("Unknown starter content version")
        for path in CONTENT:
            with path.open("rb") as stream:
                if stream.read(4) != bytes.fromhex("c1832a9e"):
                    raise ValueError(f"Invalid asset {path}. Check git lfs pull.")
        run(self.editor, self.file, "-run=DataValidation", *AUTOMATED, "-NullRHI", timeout=1200)

    def package(self, config):
        dest = ROOT / "dist" / config
        if dest.resolve() != dest:
            raise ValueError(f"Unsafe archive path {dest}")
        if dest.exists():
            shutil.rmtree(dest)
        run(self.uat, "BuildCookRun", f"-project={self.file}", f"-platform={host.TARGET}",
            f"-clientconfig={config}", "-noP4", "-unattended", "-build", "-cook", f"-map={MAP}",
            "-stage", "-pak", "-package", "-archive", f"-archivedirectory={dest}")
        return self.executable(config)

    def executable(self, config):
        folder = ROOT / "dist" / config / host.TARGET
        if host.SYSTEM == "Darwin":
            app, = folder.glob("*.app")
            binary, = (app / "Contents/MacOS").glob(self.name + "*")
        elif host.SYSTEM == "Windows":
            binary = folder.parent / "Windows" / (self.name + ".exe")
        else:
            binary = folder / (self.name + ".sh")
        if not binary.is_file():
            raise ValueError(f"Missing packaged executable {binary}")
        return binary

    def execute(self, action):
        if action in ("check", "doctor"):
            host.check()
            if action == "doctor" and host.SYSTEM == "Darwin":
                host.metal(False)
        elif action == "init":
            if host.SYSTEM == "Darwin":
                host.metal(True)
            if not Path(".git").exists():
                run("git", "init")
            run("git", "lfs", "install", "--local")
            run(self.ubt, "-projectfiles", f"-project={self.file}", "-game", "-engine")
            self.build(True)
            self.build(False)
            self.provision()
            smoke(*self.game)
        elif action == "build":
            self.build(False)
        elif action == "run":
            run(*self.game, *WINDOW)
        elif action == "editor":
            run(self.editor, self.file)
        elif action == "test":
            report = evidence("automation")
            run(*self.game, *AUTOMATED, *WINDOW, "-ExecCmds=Automation RunTests CubeRuntime.;Quit",
                f"-ReportExportPath={report}", timeout=1200)
            validate_report(report / "index.json")
            smoke(*self.game)
        elif action == "code-reflection":
            self.build(True, "-ForceHeaderGeneration")
        elif action == "code-compile":
            self.build(True)
            self.build(False)
        elif action == "code-assets":
            self.assets()
        elif action == "code-blueprints":
            # CompileAllBlueprints in 5.9 expects exact object paths, relative to /Game.
            listing = evidence("blueprints") / "assets.txt"
            files = (path.relative_to("Content") for path in Path("Content").rglob("*") if path.is_file())
            paths = [f"/Game/{p.with_suffix('').as_posix()}.{p.stem}"
                     for p in files if p.suffix in (".umap", ".uasset")]
            if not paths:
                raise ValueError("No project assets. Run just init.")
            listing.write_text("\n".join(sorted(paths)) + "\n", encoding="utf-8")
            run(self.editor, self.file, "-run=CompileAllBlueprints",
                f"-AllowListFile={listing.relative_to(ROOT).as_posix()}", "-NullRHI",
                *AUTOMATED, timeout=1200)
        elif action == "code-dependencies":
            descriptor = json.loads(self.file.read_text())
            if descriptor["EngineAssociation"] != "5.9" or {p["Name"] for p in descriptor["Plugins"]
                    if p["Enabled"]} != {"EnhancedInput", "PythonScriptPlugin"}:
                raise ValueError("Unexpected engine or plugin dependencies")
        elif action in ("code-lint", "code-analysis"):
            run(sys.executable, "guardrails/check.py", action)
        elif action == "export-debug":
            smoke(self.package("Development"))
        elif action == "export-release":
            self.package("Shipping")
        elif action == "benchmark":
            binary = self.executable("Development")
            folder = evidence("benchmark")
            output = output_directory(binary, folder)
            trace = output / "cube.utrace"
            run(binary, *WINDOW, *AUTOMATED, "-benchmark", "-fps=60",
                "-seconds=30", "-trace=cpu,frame,gpu", f"-tracefile={trace}",
                timeout=300)
            if not trace.stat().st_size:
                raise ValueError(f"Empty Unreal Insights trace {trace}")
            collect(output, folder, trace.name)
        else:
            raise ValueError(f"Unknown action {action}")


if __name__ == "__main__":
    os.chdir(ROOT)
    try:
        if sys.argv[1] == "clean":
            clean()
        else:
            Project().execute(sys.argv[1])
    except (OSError, KeyError, ValueError, subprocess.SubprocessError) as error:
        sys.exit(f"Unreal project error: {error}")
