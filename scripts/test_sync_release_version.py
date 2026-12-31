import base64
import hashlib
import tempfile
import unittest
from pathlib import Path

from sync_release_version import sync_version


class SyncReleaseVersionTest(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.pubspec = self.root / "pubspec.yaml"
        self.pubspec.write_text("name: shonenx\nversion: 2.1.8+4\n")
        self.nix = self.root / "nix/package.nix"
        self.nix.parent.mkdir()
        self.nix.write_text('  version = "2.1.7";\n    hash = "sha256-old";\n')
        self.archive = self.root / "ShonenX-linux.zip"
        self.archive.write_bytes(b"release artifact")
        self.hash = "sha256-" + base64.b64encode(
            hashlib.sha256(self.archive.read_bytes()).digest()
        ).decode("ascii")

    def assert_synced(self, version):
        self.assertIn(f"version: {version}+4\n", self.pubspec.read_text())
        self.assertIn(f'version = "{version}";', self.nix.read_text())
        self.assertIn(f'hash = "{self.hash}";', self.nix.read_text())

    def test_new_release_updates_both_and_preserves_build_number(self):
        sync_version(self.root, "2.2.0", self.archive)
        self.assert_synced("2.2.0")
        self.assertIn("name: shonenx\n", self.pubspec.read_text())

    def test_alpha_stable_hotfix_and_older_rerun(self):
        for version in ("2.2.0-alpha.1", "2.2.0-alpha.2", "2.2.0", "2.2.0-hotfix.1"):
            sync_version(self.root, version, self.archive)
            self.assert_synced(version)
        sync_version(self.root, "2.2.0", self.archive)
        sync_version(self.root, "2.1.9", self.archive)
        self.assert_synced("2.2.0-hotfix.1")

    def test_same_version_can_repair_nix_and_is_idempotent(self):
        sync_version(self.root, "2.1.8", self.archive)
        self.assert_synced("2.1.8")
        before = (self.pubspec.stat().st_mtime_ns, self.nix.stat().st_mtime_ns)
        sync_version(self.root, "2.1.8", self.archive)
        self.assertEqual(before, (self.pubspec.stat().st_mtime_ns, self.nix.stat().st_mtime_ns))

    def test_missing_linux_asset_keeps_nix_installable(self):
        before = self.nix.read_text()
        sync_version(self.root, "2.2.0")
        self.assertIn("version: 2.2.0+4", self.pubspec.read_text())
        self.assertEqual(before, self.nix.read_text())

    def test_invalid_nix_does_not_bump_pubspec(self):
        before = self.pubspec.read_text()
        self.nix.write_text('  version = "2.1.7";\n')
        with self.assertRaises(ValueError):
            sync_version(self.root, "2.2.0", self.archive)
        self.assertEqual(before, self.pubspec.read_text())


if __name__ == "__main__":
    unittest.main()
