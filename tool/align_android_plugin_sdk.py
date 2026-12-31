#!/usr/bin/env python3
"""Align cached Flutter Android plugin modules with the app compile SDK."""

from __future__ import annotations

import os
import re
from pathlib import Path


def patch_gradle_file(path: Path) -> bool:
    source = path.read_text()
    original = source

    if path.suffix == ".kts":
        source, count = re.subn(
            r"(?m)^(\s*)compileSdk\s*=.*$",
            r"\1compileSdk = 36",
            source,
        )
        if count == 0:
            source, count = re.subn(
                r"(?m)^(\s*)compileSdkVersion\s*\(.*\)\s*$",
                r"\1compileSdkVersion(36)",
                source,
            )
        if count == 0:
            match = re.search(r"(?m)^(\s*)android\s*\{", source)
            if match is None:
                return False
            indent = match.group(1) + "    "
            insert_at = source.find("\n", match.start())
            if insert_at < 0:
                return False
            source = source[: insert_at + 1] + indent + "compileSdk = 36\n" + source[insert_at + 1 :]
    else:
        source, count = re.subn(
            r"(?m)^(\s*)compileSdkVersion\b.*$",
            r"\1compileSdkVersion 36",
            source,
        )
        if count == 0:
            source, count = re.subn(
                r"(?m)^(\s*)compileSdkVersion\s+.*$",
                r"\1compileSdk = 36",
                source,
            )
        if count == 0:
            source, count = re.subn(
                r"(?m)^(\s*)compileSdk\s*=.*$",
                r"\1compileSdk = 36",
                source,
            )
        if count == 0:
            match = re.search(r"(?m)^(\s*)android\s*\{", source)
            if match is None:
                return False
            indent = match.group(1) + "    "
            insert_at = source.find("\n", match.start())
            if insert_at < 0:
                return False
            source = source[: insert_at + 1] + indent + "compileSdkVersion 36\n" + source[insert_at + 1 :]

    if source != original:
        path.write_text(source)
        return True
    return False


def main() -> None:
    cache_root = Path(os.environ.get("PUB_CACHE", Path.home() / ".pub-cache"))
    packages_root = cache_root / "hosted" / "pub.dev"
    if not packages_root.exists():
        raise SystemExit(f"Pub package cache was not found: {packages_root}")

    patched: list[str] = []
    for package in packages_root.iterdir():
        android_dir = package / "android"
        if not android_dir.is_dir():
            continue
        for filename in ("build.gradle.kts", "build.gradle"):
            gradle_file = android_dir / filename
            if gradle_file.is_file() and patch_gradle_file(gradle_file):
                patched.append(str(gradle_file))

    print(f"Aligned Android compile SDK in {len(patched)} Flutter plugin module(s).")
    for path in patched:
        print(f"  - {path}")


if __name__ == "__main__":
    main()
