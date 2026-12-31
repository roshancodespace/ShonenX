import argparse
import base64
import hashlib
import re
from pathlib import Path


def version_key(version):
    match = re.fullmatch(r"(\d+)\.(\d+)\.(\d+)(?:-([\w.-]+))?", version)
    if not match:
        raise ValueError(f"Invalid version: {version}")
    major, minor, patch, suffix = match.groups()
    suffix = (suffix or "").lower()
    label_match = re.match(r"([a-z]+)(?:[._-]?(\d+))?", suffix)
    label = label_match[1] if label_match else suffix
    number = int(label_match[2] or 0) if label_match else 0
    rank = {
        "test": 10,
        "dev": 15,
        "alpha": 20,
        "beta": 30,
        "rc": 40,
        "preview": 40,
        "": 50,
        "hotfix": 60,
        "fix": 60,
        "patch": 60,
    }.get(label, 25)
    return int(major), int(minor), int(patch), rank, label, number


def replace_once(text, pattern, replacement):
    result, count = re.subn(pattern, lambda _: replacement, text, flags=re.M)
    if count != 1:
        raise ValueError(f"Expected exactly one match for {pattern}")
    return result


def sync_version(root, version, linux_zip=None):
    pubspec = root / "pubspec.yaml"
    pubspec_text = pubspec.read_text()
    version_pattern = r"^version:[ \t]*(\S+)[ \t]*$"
    match = re.search(version_pattern, pubspec_text, re.M)
    if not match:
        raise ValueError("Missing pubspec version")

    current, separator, build = match[1].partition("+")
    if version_key(version) < version_key(current):
        print(f"Skipping older release {version}; pubspec is at {current}.")
        return

    target = f"{version}{separator}{build}"
    updated_pubspec = replace_once(pubspec_text, version_pattern, f"version: {target}")

    if linux_zip is not None:
        nix = root / "nix/package.nix"
        nix_text = nix.read_text()
        nix_version_pattern = r'^  version = "([^"]+)";$'
        nix_match = re.search(nix_version_pattern, nix_text, re.M)
        if not nix_match:
            raise ValueError("Missing Nix package version")

        if version_key(version) >= version_key(nix_match[1]):
            with linux_zip.open("rb") as archive:
                digest = hashlib.file_digest(archive, "sha256").digest()
            sri = "sha256-" + base64.b64encode(digest).decode("ascii")
            updated_nix = replace_once(nix_text, nix_version_pattern, f'  version = "{version}";')
            updated_nix = replace_once(updated_nix, r'^    hash = "[^"]+";$', f'    hash = "{sri}";')
            if updated_nix != nix_text:
                nix.write_text(updated_nix)
        else:
            print(f"Skipping older Nix release {version}; package is at {nix_match[1]}.")
    else:
        print("::warning::No Linux ZIP for this release; keeping the existing Nix version and hash.")

    if updated_pubspec != pubspec_text:
        pubspec.write_text(updated_pubspec)


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("version")
    parser.add_argument("--linux-zip", type=Path)
    args = parser.parse_args()
    sync_version(Path.cwd(), args.version, args.linux_zip)
