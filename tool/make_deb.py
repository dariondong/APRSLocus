"""Package a native Flutter Linux release bundle on Deepin 25.

Usage: python3 tool/make_deb.py --arch amd64
       python3 tool/make_deb.py --arch arm64 --output-dir output/linux
Requires dpkg-dev and the build-time libraries on the target distribution.
Runtime dependencies are resolved from every bundled ELF by dpkg-shlibdeps.
"""

import argparse
import hashlib
from pathlib import Path
import re
import shutil
import stat
import struct
import subprocess
import tempfile


ROOT = Path(__file__).resolve().parent.parent
ARCHITECTURES = {"amd64": ("x64", 62), "arm64": ("arm64", 183)}
APP_ID = "com.aprslocus.aprslocus"


def debian_version(version):
    matched = re.fullmatch(r"(\d+\.\d+\.\d+)(?:-([0-9A-Za-z.-]+))?(?:\+(\d+))?", version)
    if not matched:
        raise ValueError("Invalid pubspec version: " + version)
    base, prerelease, build = matched.groups()
    return base + ("~" + prerelease if prerelease else "") + ("+" + build if build else "")


def pubspec_version():
    matched = re.search(r"^version:\s*(\S+)", (ROOT / "pubspec.yaml").read_text(), re.M)
    if not matched:
        raise ValueError("Missing version in pubspec.yaml")
    version = matched.group(1)
    debian_version(version)
    return version


def validate_bundle(bundle, architecture):
    bundle = bundle.resolve()
    for relative in ("aprslocus", "lib/libapp.so", "lib/libflutter_linux_gtk.so", "data/icudtl.dat"):
        required = bundle / relative
        if not required.is_file() or not required.stat().st_size:
            raise ValueError("Missing or empty bundle file: " + str(required))
    if not (bundle / "data/flutter_assets").is_dir():
        raise ValueError("Missing data/flutter_assets")
    if not (bundle / "aprslocus").stat().st_mode & stat.S_IXUSR:
        raise ValueError("aprslocus is not executable")
    elf_files = []
    for entry in sorted(bundle.rglob("*")):
        if entry.is_symlink():
            destination = entry.resolve()
            if not destination.is_relative_to(bundle) or not destination.exists():
                raise ValueError("Broken or escaping bundle symlink: " + str(entry))
            if Path(entry.readlink()).is_absolute():
                raise ValueError("Absolute bundle symlink: " + str(entry))
        elif not entry.is_dir() and not entry.is_file():
            raise ValueError("Unsupported bundle entry: " + str(entry))
        if not entry.is_file():
            continue
        with entry.open("rb") as stream:
            header = stream.read(20)
        is_elf = header.startswith(b"\x7fELF")
        if entry.name == "aprslocus" or ".so" in entry.name or is_elf:
            machine = struct.unpack_from("<H", header, 18)[0] if len(header) >= 20 else None
            if not is_elf or header[4:6] != b"\x02\x01" or machine != ARCHITECTURES[architecture][1]:
                raise ValueError("Not a 64-bit " + architecture + " ELF: " + str(entry))
            if not entry.is_symlink():
                elf_files.append(entry.relative_to(bundle))
    return elf_files


def runtime_dependencies(stage, elf_files, work):
    debian = work / "debian"
    debian.mkdir()
    (debian / "control").write_text(
        "Source: aprslocus\n\nPackage: aprslocus\nArchitecture: any\n"
        "Description: APRS client and radio tools\n"
    )
    library_dir = stage / "usr/lib/aprslocus/lib"
    command = ["dpkg-shlibdeps", "-O", "-l" + str(library_dir)]
    command.extend("-e" + str(stage / "usr/lib/aprslocus" / entry) for entry in elf_files)
    result = subprocess.run(command, cwd=work, text=True, stdout=subprocess.PIPE, check=True)
    matched = re.search(r"^shlibs:Depends=(.+)$", result.stdout, re.M)
    if not matched:
        raise ValueError("dpkg-shlibdeps returned no runtime dependencies")
    return matched.group(1) + ", ca-certificates, xdg-utils, libegl1"


def package_bundle(bundle, architecture, version, output_dir):
    package_version = debian_version(version)
    elf_files = validate_bundle(bundle, architecture)
    host_arch = subprocess.check_output(["dpkg", "--print-architecture"], text=True).strip()
    if host_arch != architecture:
        raise ValueError("Build/package natively: host is " + host_arch + ", requested " + architecture)
    output_dir.mkdir(parents=True, exist_ok=True)
    output = output_dir.resolve() / ("APRSLocus_" + version + "_deepin25_" + architecture + ".deb")
    with tempfile.TemporaryDirectory(prefix="aprslocus-deb-") as temporary:
        work = Path(temporary)
        stage = work / "package"
        control_dir = stage / "DEBIAN"
        control_dir.mkdir(parents=True)
        shutil.copytree(bundle, stage / "usr/lib/aprslocus", symlinks=True)
        launcher = stage / "usr/bin/aprslocus"
        launcher.parent.mkdir(parents=True)
        launcher.write_text('#!/bin/sh\nexec /usr/lib/aprslocus/aprslocus "$@"\n')
        launcher.chmod(0o755)
        desktop = stage / "usr/share/applications" / (APP_ID + ".desktop")
        desktop.parent.mkdir(parents=True)
        shutil.copyfile(ROOT / "linux/aprslocus.desktop", desktop)
        icon = stage / "usr/share/icons/hicolor/256x256/apps" / (APP_ID + ".png")
        icon.parent.mkdir(parents=True)
        shutil.copyfile(ROOT / "assets/tray_icon.png", icon)
        copyright_file = stage / "usr/share/doc/aprslocus/copyright"
        copyright_file.parent.mkdir(parents=True)
        shutil.copyfile(ROOT / "LICENSE", copyright_file)
        for entry in stage.rglob("*"):
            if not entry.is_symlink():
                entry.chmod(0o755 if entry.is_dir() or entry.stat().st_mode & 0o111 else 0o644)
        dependencies = runtime_dependencies(stage, elf_files, work)
        installed_size = sum(entry.stat().st_size for entry in stage.rglob("*") if entry.is_file())
        (control_dir / "control").write_text(
            "Package: aprslocus\n"
            "Version: " + package_version + "\n"
            "Architecture: " + architecture + "\n"
            "Maintainer: APRSLocus contributors <noreply@github.com>\n"
            "Section: hamradio\n"
            "Priority: optional\n"
            "Homepage: https://github.com/dariondong/APRSLocus\n"
            "Installed-Size: " + str((installed_size + 1023) // 1024) + "\n"
            "Depends: " + dependencies + "\n"
            "Recommends: libgl1-mesa-dri, libegl-mesa0, fonts-noto-cjk\n"
            "Suggests: libhamlib-utils\n"
            "Description: APRS client and radio tools\n"
            " Map, messaging and radio connectivity for amateur packet radio.\n"
            " Native Linux desktop package built for Deepin 25.\n"
        )
        subprocess.run(
            ["dpkg-deb", "--build", "--root-owner-group", "-Zxz", str(stage), str(output)],
            check=True,
        )
    with output.open("rb") as stream:
        digest = hashlib.file_digest(stream, "sha256").hexdigest()
    output.with_suffix(".deb.sha256").write_text(digest + "  " + output.name + "\n")
    print(output)
    return output


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--arch", required=True, choices=ARCHITECTURES)
    parser.add_argument("--bundle", type=Path)
    parser.add_argument("--output-dir", type=Path, default=ROOT / "output/linux")
    arguments = parser.parse_args()
    bundle = arguments.bundle or ROOT / "build/linux" / ARCHITECTURES[arguments.arch][0] / "release/bundle"
    try:
        package_bundle(bundle, arguments.arch, pubspec_version(), arguments.output_dir)
    except (ValueError, OSError, subprocess.CalledProcessError) as error:
        parser.exit(1, "ERROR: " + str(error) + "\n")


if __name__ == "__main__":
    main()
