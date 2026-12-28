"""Install checksum-pinned dependencies into this project only."""
import hashlib
from pathlib import Path
import platform
import shutil
import subprocess
import sys
import tarfile
import tempfile
import zipfile

TOOLS = Path(".tools").resolve()
RELEASE = "https://github.com/godotengine/godot-builds/releases/download/4.8-stable/Godot_v4.8-stable_"
EDITORS = {
    ("Darwin", "arm64"): ("macos.arm64", "dfeed8673bc0795672fd895cec7ec0b0a7fe11185b1bff75cfe9883af6f1868a"),
    ("Darwin", "x86_64"): ("macos.x86_64", "257f25b6b488a922db01ada7bb417284d77b8655cde27bb7f52a2835db39fdde"),
    ("Linux", "x86_64"): ("linux.x86_64", "df6cc1aa1dab73ae61bfe9607a4cbcd8e9d8312f1c2792bc7234c2c3bb3b8893"),
    ("Windows", "AMD64"): ("win64.exe", "a7e86c1dcbf8a1846f5f26c3d35a2bdd222459b5fc74c52f13f4422941e38001"),
}
HOST = platform.system()
FLAVOR, EDITOR_HASH = EDITORS[HOST, platform.machine()]
EDITOR = TOOLS / {
    "Darwin": "Godot.app/Contents/MacOS/Godot",
    "Linux": "Godot_v4.8-stable_linux.x86_64",
    "Windows": "Godot_v4.8-stable_win64_console.exe",
}[HOST]


def download(url, digest):
    cache = TOOLS / "downloads"
    cache.mkdir(parents=True, exist_ok=True)
    file = cache / url.split("/")[-1]
    incoming = file.with_suffix(".partial")
    if not file.exists():
        print(f"Downloading {url}", flush=True)
        subprocess.run(["curl", "-fsSL", "--retry", "3", "-o", incoming, url], check=True)
    source = file if file.exists() else incoming
    with source.open("rb") as stream:
        if hashlib.file_digest(stream, "sha256").hexdigest() != digest:
            sys.exit(f"SHA256 mismatch for {source}")
    if source != file:
        source.replace(file)
    return file


def dependency(repo, version, digest):
    archive = download(f"https://codeload.github.com/{repo}/tar.gz/refs/tags/{version}", digest)
    target = TOOLS / repo.split("/")[1]
    stamp = target / ".archive-sha256"
    if target.exists():
        if stamp.read_text() != digest:
            sys.exit(f"Stale {target}. Move it aside and rerun just init.")
        return
    with tempfile.TemporaryDirectory(dir=TOOLS) as temp, tarfile.open(archive) as source:
        source.extractall(temp, filter="data")
        root, = Path(temp).iterdir()
        (root / stamp.name).write_text(digest)
        root.rename(target)


def install():
    dependency("godotengine/godot-cpp", "10.0.1-stable", "c9add3f7bc69b3f893071a30179553e59b3f150c5c589a925830ee36c2daa239")
    dependency("google/googletest", "v1.17.0", "65fab701d9829d38cb77c14acdc431d2108bfdbf8979e40eb8ae567edf10b27c")
    editor = download(RELEASE + FLAVOR + ".zip", EDITOR_HASH)
    if not EDITOR.exists():
        if HOST == "Darwin":
            subprocess.run(["ditto", "-x", "-k", editor, TOOLS], check=True)
        else:
            with zipfile.ZipFile(editor) as bundle:
                bundle.extractall(TOOLS)
            EDITOR.chmod(0o755)
    templates = download(RELEASE + "export_templates.tpz", "b8469c093e25fab3b78c8e3e12474cd962550116ba363eac7bb83adc9c730c78")
    with zipfile.ZipFile(templates) as bundle:
        for member in bundle.namelist():
            if member.startswith({"Darwin": "templates/macos.zip", "Linux": "templates/linux_",
                                  "Windows": "templates/windows_"}[HOST]):
                if HOST == "Darwin" or "x86_64" in member:
                    with bundle.open(member) as src, (TOOLS / Path(member).name).open("wb") as target:
                        shutil.copyfileobj(src, target)
