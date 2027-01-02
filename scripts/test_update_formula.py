import copy
import hashlib
import importlib.util
import io
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch


spec = importlib.util.spec_from_file_location("update_formula", Path(__file__).with_name("update-formula.py"))
updater = importlib.util.module_from_spec(spec)
spec.loader.exec_module(updater)

NAMES = [f"cot-cli_0.2.0_{system}.tar.gz" for system in ("darwin_arm64", "darwin_amd64", "linux_arm64", "linux_amd64")]


class UpdateFormulaTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.formula = Path(self.temp.name) / "Formula/cot-cli.rb"
        base = f"https://github.com/cot-intelligence/cli/releases/download/v0.2.0/"
        self.files = {base + name: name.encode() for name in NAMES}
        self.release = {
            "tag_name": "v0.2.0",
            "draft": False,
            "prerelease": False,
            "assets": [{
                "name": name,
                "state": "uploaded",
                "browser_download_url": base + name,
                "digest": "sha256:" + hashlib.sha256(name.encode()).hexdigest(),
                "size": len(name),
            } for name in NAMES],
        }

    def update(self, release=None):
        with patch.object(updater, "urlopen", side_effect=lambda url, timeout: io.BytesIO(self.files[url])):
            updater.update(release or self.release, path=self.formula)

    def rejected(self, release=None):
        before = self.formula.read_text() if self.formula.exists() else None
        with self.assertRaises(ValueError):
            self.update(release)
        self.assertEqual(self.formula.read_text() if self.formula.exists() else None, before)

    def test_each_system_gets_its_own_download(self):
        self.update()
        text = self.formula.read_text()
        self.assertIn('version "0.2.0"', text)
        blocks = {
            "darwin_arm64": text.split("on_macos")[1].split("on_arm")[1].split("on_intel")[0],
            "darwin_amd64": text.split("on_macos")[1].split("on_intel")[1].split("on_linux")[0],
            "linux_arm64": text.split("on_linux")[1].split("on_arm")[1].split("on_intel")[0],
            "linux_amd64": text.split("on_linux")[1].split("on_intel")[1],
        }
        for system, block in blocks.items():
            name = f"cot-cli_0.2.0_{system}.tar.gz"
            self.assertIn(f"/v0.2.0/{name}", block)
            self.assertIn(hashlib.sha256(name.encode()).hexdigest(), block)

    def test_corrupt_download_is_rejected(self):
        self.files[next(reversed(self.files))] = b"modified"
        self.rejected()

    def test_missing_system_or_digest_is_rejected(self):
        release = copy.deepcopy(self.release)
        release["assets"].pop()
        self.rejected(release)
        release = copy.deepcopy(self.release)
        del release["assets"][0]["digest"]
        self.rejected(release)

    def test_unpublished_and_odd_versions_are_rejected(self):
        for change in ({"draft": True}, {"prerelease": True}, {"tag_name": "v0.2.0-rc1"}, {"tag_name": "0.2.0"}):
            self.rejected({**copy.deepcopy(self.release), **change})

    def test_downgrade_is_rejected(self):
        self.update()
        self.formula.write_text(self.formula.read_text().replace('version "0.2.0"', 'version "0.10.0"'))
        self.rejected()

    def test_published_formula_keeps_its_text(self):
        published = Path(__file__).resolve().parents[1] / "Formula/cot-cli.rb"
        self.assertTrue(published.read_text().endswith(updater.PACKAGES["cot-cli"]["tail"]))

    def test_safe_is_for_apple_silicon_only(self):
        names = [f"cot-safe_0.1.0_darwin_{arch}.tar.gz" for arch in ("arm64",)]
        base = "https://github.com/cot-intelligence/safe/releases/download/v0.1.0/"
        self.files = {base + name: name.encode() for name in names}
        release = {**self.release, "tag_name": "v0.1.0", "assets": [{
            "name": name, "state": "uploaded", "browser_download_url": base + name,
            "digest": "sha256:" + hashlib.sha256(name.encode()).hexdigest(), "size": len(name),
        } for name in names]}
        with patch.object(updater, "urlopen", side_effect=lambda url, timeout: io.BytesIO(self.files[url])):
            updater.update(release, "cot-safe", self.formula)
        text = self.formula.read_text()
        self.assertIn("class CotSafe < Formula", text)
        self.assertIn("depends_on :macos", text)
        self.assertIn("depends_on arch: :arm64", text)
        self.assertNotIn("on_linux", text)
        self.assertNotIn("on_intel", text)
        for name in names:
            self.assertIn(base + name, text)


if __name__ == "__main__":
    unittest.main()
