from hashlib import sha256
from pathlib import Path
import json
import os
from shutil import which
import subprocess


def run(*arguments, cwd=None):
    subprocess.run(arguments, cwd=cwd, check=True)


def bb_json(*arguments):
    result = subprocess.run(
        ("bb", *arguments, "--json"), check=True, stdout=subprocess.PIPE, text=True
    )
    return json.loads(result.stdout)


def source_fingerprint(plugin):
    digest = sha256()
    for folder, directories, files in os.walk(plugin):
        directories[:] = sorted(set(directories) - {".git", "dist", "node_modules"})
        for filename in sorted(files):
            source = Path(folder) / filename
            digest.update(str(source.relative_to(plugin)).encode())
            digest.update(b"\0")
            digest.update(sha256(source.read_bytes()).digest())
    return digest.hexdigest()


def main():
    library = Path(__file__).resolve().parent
    if which("bb") is None:
        print("bb is unavailable. Run chezmoi apply after installing bb to register its plugins.")
        return
    try:
        status = bb_json("status")
    except subprocess.CalledProcessError:
        print("Start bb and run chezmoi apply to register its plugins.")
        return

    expected_data_dir = library.parents[2] / ".bb"
    if Path(status["dataDir"]).resolve() != expected_data_dir.resolve():
        print(f"Run this setup against the local bb server at {expected_data_dir}.")
        return

    installed = {plugin["source"]: plugin for plugin in bb_json("plugin", "list")["plugins"]}
    for manifest in sorted(library.glob("*/package.json")):
        plugin = manifest.parent
        source = f"path:{plugin}"
        registration = installed.get(source)
        stamp = plugin / "dist/.source-fingerprint"
        fingerprint = source_fingerprint(plugin)
        needs_build = (
            not (stamp.parent / "server.js").is_file()
            or not stamp.is_file()
            or stamp.read_text().strip() != fingerprint
        )
        if needs_build:
            run("npm", "ci", "--no-audit", "--no-fund", cwd=plugin)
            run("bb", "plugin", "build", str(plugin))

        if registration is None:
            run("bb", "plugin", "install", source, "--yes")
        elif needs_build and registration["enabled"]:
            run("bb", "plugin", "reload", registration["id"])

        if needs_build:
            stamp.write_text(fingerprint + "\n")

    if (library / "codex-low-titles/package.json").is_file() and which("codex"):
        choice = bb_json("settings", "ai-services", "show")["selections"]["thread-title"]
        if choice["mode"] == "automatic":
            login = subprocess.run(("codex", "login", "status"), stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
            if login.returncode == 0:
                run("bb", "settings", "ai-services", "set", "thread-title", "codex-low", "--plugin", "codex-low-titles")


if __name__ == "__main__":
    main()
