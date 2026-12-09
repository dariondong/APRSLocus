"""Exercise Linux bundle validation, real DEB assembly and release wiring.

Run with python3 tool/check_linux_packaging.py (requires a C compiler and dpkg-dev).
"""

import hashlib
import io
from pathlib import Path
import shutil
import struct
import subprocess
import tarfile
import tempfile
import unittest

from make_deb import ARCHITECTURES, APP_ID, ROOT, debian_version, package_bundle, validate_bundle


def fixture_bundle(parent, architecture):
    bundle = parent / "bundle"
    (bundle / "lib").mkdir(parents=True)
    (bundle / "data/flutter_assets").mkdir(parents=True)
    header = bytearray(64)
    header[:6] = b"\x7fELF\x02\x01"
    struct.pack_into("<H", header, 18, ARCHITECTURES[architecture][1])
    for relative in ("aprslocus", "lib/libapp.so", "lib/libflutter_linux_gtk.so"):
        (bundle / relative).write_bytes(header)
    (bundle / "aprslocus").chmod(0o755)
    (bundle / "data/icudtl.dat").write_bytes(b"fixture ICU data")
    (bundle / "data/flutter_assets/fixture.txt").write_text("fixture assets\n")
    return bundle


class BundleTests(unittest.TestCase):
    def test_both_architectures_and_mismatch(self):
        for architecture in ARCHITECTURES:
            with self.subTest(architecture=architecture), tempfile.TemporaryDirectory() as temporary:
                bundle = fixture_bundle(Path(temporary), architecture)
                self.assertEqual(len(validate_bundle(bundle, architecture)), 3)
                wrong_architecture = "arm64" if architecture == "amd64" else "amd64"
                with self.assertRaisesRegex(ValueError, "ELF"):
                    validate_bundle(bundle, wrong_architecture)

    def test_missing_files_and_execution_bit(self):
        for relative in ("aprslocus", "lib/libapp.so", "lib/libflutter_linux_gtk.so", "data/icudtl.dat", "data/flutter_assets"):
            with self.subTest(relative=relative), tempfile.TemporaryDirectory() as temporary:
                bundle = fixture_bundle(Path(temporary), "amd64")
                missing = bundle / relative
                if missing.is_dir():
                    shutil.rmtree(missing)
                else:
                    missing.unlink()
                with self.assertRaises(ValueError):
                    validate_bundle(bundle, "amd64")
        with tempfile.TemporaryDirectory() as temporary:
            bundle = fixture_bundle(Path(temporary), "amd64")
            (bundle / "aprslocus").chmod(0o644)
            with self.assertRaisesRegex(ValueError, "executable"):
                validate_bundle(bundle, "amd64")

    def test_every_shared_library_is_checked(self):
        with tempfile.TemporaryDirectory() as temporary:
            bundle = fixture_bundle(Path(temporary), "amd64")
            (bundle / "lib/libplugin.so").write_bytes(b"not ELF")
            with self.assertRaisesRegex(ValueError, "ELF"):
                validate_bundle(bundle, "amd64")

    def test_packaging_rejects_host_architecture_mismatch(self):
        host_architecture = subprocess.check_output(["dpkg", "--print-architecture"], text=True).strip()
        wrong_architecture = "arm64" if host_architecture == "amd64" else "amd64"
        with tempfile.TemporaryDirectory() as temporary:
            parent = Path(temporary)
            bundle = fixture_bundle(parent, wrong_architecture)
            with self.assertRaisesRegex(ValueError, "Build/package natively"):
                package_bundle(bundle, wrong_architecture, "2.3.4", parent / "output")

    def test_symlinks(self):
        for target in ("../../outside", "/etc/passwd", "missing"):
            with self.subTest(target=target), tempfile.TemporaryDirectory() as temporary:
                bundle = fixture_bundle(Path(temporary), "amd64")
                (bundle / "lib/unsafe").symlink_to(target)
                with self.assertRaisesRegex(ValueError, "symlink"):
                    validate_bundle(bundle, "amd64")
        with tempfile.TemporaryDirectory() as temporary:
            bundle = fixture_bundle(Path(temporary), "amd64")
            (bundle / "lib/alias.so").symlink_to("libapp.so")
            self.assertEqual(len(validate_bundle(bundle, "amd64")), 3)

    def test_versions(self):
        self.assertEqual(debian_version("2.3.4+20304"), "2.3.4+20304")
        self.assertEqual(debian_version("2.3.4-test.1+7"), "2.3.4~test.1+7")
        for version in ("", "v2.3.4", "2.3.4\nArchitecture: arm64", "../../2.3.4"):
            with self.subTest(version=version), self.assertRaises(ValueError):
                debian_version(version)
        subprocess.run(["dpkg", "--compare-versions", debian_version("2.3.4-test.1"), "lt", "2.3.4"], check=True)

    @unittest.skipUnless(Path("/etc/debian_version").exists(), "Real dependency resolution requires a Debian-family package database")
    def test_real_package(self):
        architecture = subprocess.check_output(["dpkg", "--print-architecture"], text=True).strip()
        self.assertIn(architecture, ARCHITECTURES)
        compiler = shutil.which("cc") or shutil.which("clang") or shutil.which("gcc")
        self.assertIsNotNone(compiler, "Install a C compiler to test real DEB assembly")
        with tempfile.TemporaryDirectory() as temporary:
            parent = Path(temporary)
            bundle = fixture_bundle(parent, architecture)
            executable = bundle / "aprslocus"
            subprocess.run([compiler, "-x", "c", "-o", str(executable), "-"], input="int main(void) { return 0; }\n", text=True, check=True)
            for relative in ("lib/libapp.so", "lib/libflutter_linux_gtk.so"):
                shutil.copyfile(executable, bundle / relative)
            (bundle / "lib/alias.so").symlink_to("libapp.so")
            package = package_bundle(bundle, architecture, "2.3.4-test.1+7", parent / "output")
            self.assertIn("_deepin25_" + architecture + ".deb", package.name)
            for field, expected in (("Package", "aprslocus"), ("Architecture", architecture), ("Version", "2.3.4~test.1+7")):
                actual = subprocess.check_output(["dpkg-deb", "-f", str(package), field], text=True).strip()
                self.assertEqual(actual, expected)
            depends = subprocess.check_output(["dpkg-deb", "-f", str(package), "Depends"], text=True)
            for dependency in ("libc6", "ca-certificates", "xdg-utils", "libegl1"):
                self.assertIn(dependency, depends)
            contents = subprocess.check_output(["dpkg-deb", "--fsys-tarfile", str(package)])
            with tarfile.open(fileobj=io.BytesIO(contents)) as archive:
                members = {entry.name.removeprefix("./"): entry for entry in archive.getmembers()}
                for relative in ("usr/bin/aprslocus", "usr/lib/aprslocus/aprslocus"):
                    self.assertEqual(members[relative].mode, 0o755)
                for relative in ("usr/lib/aprslocus/data/icudtl.dat", "usr/lib/aprslocus/data/flutter_assets/fixture.txt", "usr/share/applications/" + APP_ID + ".desktop", "usr/share/icons/hicolor/256x256/apps/" + APP_ID + ".png", "usr/share/doc/aprslocus/copyright"):
                    self.assertIn(relative, members)
                self.assertTrue(members["usr/lib/aprslocus/lib/alias.so"].issym())
                self.assertTrue(all(entry.uid == 0 and entry.gid == 0 for entry in members.values()))
                launcher = archive.extractfile(members["usr/bin/aprslocus"]).read().decode()
                self.assertIn('exec /usr/lib/aprslocus/aprslocus "$@"', launcher)
            expected_digest = hashlib.sha256(package.read_bytes()).hexdigest()
            self.assertEqual(package.with_suffix(".deb.sha256").read_text(), expected_digest + "  " + package.name + "\n")

    def test_workflow_wiring(self):
        linux = (ROOT / ".github/workflows/linux-build.yml").read_text()
        release = (ROOT / ".github/workflows/build-release.yml").read_text()
        ci = (ROOT / ".github/workflows/ci-test.yml").read_text()
        for snippet in ("ubuntu-24.04-arm", "arch: amd64", "arch: arm64", "linuxdeepin/deepin@sha256:", "tool/setup_linux_flutter.sh", "tool/make_deb.py --arch", "tool/smoke_linux_deb.sh", "APRSLocus-Linux-${{ matrix.arch }}", "path: output/linux/*", "if-no-files-found: error"):
            self.assertIn(snippet, linux)
        for workflow in (release, ci):
            self.assertIn("uses: ./.github/workflows/linux-build.yml", workflow)
        self.assertEqual(release.count("APRSLocus-Linux-*/*.deb"), 2)  # GitHub Release 上传用；OSS 更新渠道不再传 deb
        self.assertIn("*.apk|*.exe|*.ipa|*.deb)", release)
        self.assertIn("build-ios, build-linux]", release)
        self.assertIn("tool/check_linux_packaging.py", ci)


if __name__ == "__main__":
    unittest.main(verbosity=2)
