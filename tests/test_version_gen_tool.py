import subprocess
import tempfile
import unittest
from pathlib import Path


REPO_ROOT = Path(__file__).resolve().parents[1]
VERSION_GEN_BINARY = REPO_ROOT / ".build" / "debug" / "VersionGenTool-tool"


class VersionGenToolTests(unittest.TestCase):
    def run_version_gen(self, version: str) -> tuple[subprocess.CompletedProcess[str], str | None]:
        with tempfile.TemporaryDirectory() as tmpdir:
            tmp = Path(tmpdir)
            version_path = tmp / "VERSION"
            output_path = tmp / "GeneratedVersion.swift"
            version_path.write_text(f"{version}\n", encoding="utf-8")

            result = subprocess.run(
                [
                    str(VERSION_GEN_BINARY),
                    str(version_path),
                    str(output_path),
                ],
                cwd=REPO_ROOT,
                capture_output=True,
                text=True,
            )

            output_text = output_path.read_text(encoding="utf-8") if output_path.exists() else None
            return result, output_text

    def test_accepts_head_week_patch_version(self) -> None:
        self.assertTrue(VERSION_GEN_BINARY.exists(), f"missing test binary: {VERSION_GEN_BINARY}")
        for version in ("2.2653.0", "1.2701.12"):
            result, output_text = self.run_version_gen(version)

            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertIsNotNone(output_text)
            self.assertIn(f'static let current = "{version}"', output_text)

    def test_rejects_versions_outside_the_format(self) -> None:
        self.assertTrue(VERSION_GEN_BINARY.exists(), f"missing test binary: {VERSION_GEN_BINARY}")
        for version in ("1.261128.2", "0.2653.0", "02.2653.0", "2.2600.0", "2.2654.0", "2.2653.01", "2.2653"):
            result, _ = self.run_version_gen(version)

            self.assertNotEqual(result.returncode, 0, version)
            self.assertIn("VERSION must match HEAD.YEARWEEK.PATCH", f"{result.stdout}\n{result.stderr}")

if __name__ == "__main__":
    unittest.main()
