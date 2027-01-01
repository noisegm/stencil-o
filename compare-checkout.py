"""Compare checkout with ovnfs 0.2.6 using an isolated Git repository."""

import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile


def executable(variable, default):
    name = os.environ.get(variable, default)
    path = shutil.which(name)
    if not path:
        raise SystemExit(f"Set {variable} to the executable path for {default}.")
    return str(Path(path).resolve())


def compare(root):
    upstream = executable("OVNFS_BIN", "ovnfs")
    port = executable("CHECKOUT_BIN", "checkout")
    if upstream == port:
        raise SystemExit("Use two different executables.")
    project = root / "project"
    project.mkdir()
    for home in ("upstream", "port"):
        (root / home).mkdir()

    def run(program, *args):
        home = root / ("upstream" if program == upstream else "port")
        return subprocess.check_output(
            [program, *args],
            cwd=project,
            env={"PATH": os.environ["PATH"], "HOME": str(home), "GIT_CONFIG_NOSYSTEM": "1"},
            timeout=120,
            text=True,
        )

    def check(*args):
        def result(binary):
            return json.loads(run(binary, "--json", *args))

        reference, actual = result(upstream), result(port)
        label = " ".join(args)
        if reference != actual:
            raise SystemExit(f"{label}\novnfs   {reference!r}\ncheckout {actual!r}")
        print("PASS", label)

    run("git", "init", "-q")
    (project / "note").write_text("hello\n")
    (project / ".gitignore").write_text("out/\n")
    (project / "out").mkdir()
    (project / "out/test").write_text("temp\n")
    run("git", "add", ".")
    run("git", "-c", "user.name=Fixture", "-c", "user.email=test@example.org", "commit", "-qm", "Fixture")
    try:
        version = json.loads(run(upstream, "--json", "version"))["version"]
        if version.lstrip("v") != "0.2.6":
            raise SystemExit(f"Expected ovnfs 0.2.6, found {version}.")
        check("plan", ".")
        for path in ("note", "missing", "out/test", "out/gone"):
            check("explain", ".", path)
        check("explain", ".", "note", "--rule", "local note")
        (project / ".o2").mkdir()
        (project / ".o2/ovnfs.yml").write_text("rules: |\n  local note\n")
        check("plan", ".")
        check("explain", ".", "note")
        (project / "note").write_text("local edit\n")
        (project / "src").mkdir()
        (project / "src/file").write_text("untracked\n")
        check("plan", "./src")
        check("plan", ".", "--rule", "hidden src/")
    finally:
        # ovnfs starts a daemon on demand in its disposable home.
        run(upstream, "stop")


if __name__ == "__main__":
    # Keep the daemon socket below the macOS Unix path limit.
    base = "/tmp" if sys.platform == "darwin" else None
    with tempfile.TemporaryDirectory(prefix="compare-", dir=base) as directory:
        compare(Path(directory).resolve())
