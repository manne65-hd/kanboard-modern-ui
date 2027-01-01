#!/usr/bin/env python3
"""Build a signed Android bundle with credentials supplied at the terminal."""

import getpass
import os
from pathlib import Path
import subprocess
import sys
import warnings


def main():
    """Prompt only after dependency resolution and replace this process with Flutter."""
    os.chdir(Path(__file__).resolve().parents[1])
    if not sys.stdin.isatty():
        sys.exit("An interactive terminal is required.")
    for name in ("UPLOAD_STORE", "UPLOAD_ALIAS", "STORE_PASSWORD", "KEY_PASSWORD"):
        os.environ.pop("KB_MUI_" + name, None)
    subprocess.run(["flutter", "pub", "get", "--enforce-lockfile"], check=True)
    # Never fall back to echoed input.
    warnings.simplefilter("error", getpass.GetPassWarning)

    def prompt(label):
        value = getpass.getpass(label)
        if not value:
            sys.exit("Empty input. Build cancelled.")
        return value

    try:
        store = Path(prompt("JKS path (hidden): ")).expanduser()
        if not store.is_absolute() or not store.is_file():
            sys.exit("Expected an existing keystore with an absolute path.")
        alias = prompt("Key alias (hidden): ")
        store_password = prompt("Keystore password: ")
        key_password = prompt("Key password: ")
    except (EOFError, KeyboardInterrupt, getpass.GetPassWarning):
        sys.exit("Secure input unavailable or cancelled.")

    # Keep secrets out of command arguments and avoid reusable Gradle state.
    env = os.environ.copy()
    env["GRADLE_OPTS"] = (
        env.get("GRADLE_OPTS", "")
        + " -Dorg.gradle.daemon=false -Dorg.gradle.configuration-cache=false"
        + " -Dorg.gradle.caching=false"
    )
    env.update(
        KB_MUI_UPLOAD_STORE=str(store),
        KB_MUI_UPLOAD_ALIAS=alias,
        KB_MUI_STORE_PASSWORD=store_password,
        KB_MUI_KEY_PASSWORD=key_password,
    )
    os.execvpe("flutter", ["flutter", "build", "appbundle", "--release", "--no-pub"], env)


if __name__ == "__main__":
    main()
