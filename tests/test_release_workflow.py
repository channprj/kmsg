import os
import re
import subprocess
import tempfile
import textwrap
import unittest
from pathlib import Path


REPO_ROOT = Path(__file__).resolve().parents[1]
WORKFLOW_PATH = REPO_ROOT / ".github" / "workflows" / "release.yml"


def python_block(step_name: str) -> str:
    """The first Python heredoc of a workflow step."""
    workflow = WORKFLOW_PATH.read_text(encoding="utf-8")
    step = workflow.split(f"- name: {step_name}\n", 1)[1]
    return textwrap.dedent(re.search(r"python3 <<'PY'[^\n]*\n(.*?)\n\s*PY\n", step, re.DOTALL).group(1))


class ReleaseWorkflowTests(unittest.TestCase):
    def test_release_tag_check(self) -> None:
        script = python_block("Resolve release tag")

        def accepts(tag: str, source: str) -> bool:
            return subprocess.run(
                ["python3", "-c", script],
                env={**os.environ, "TAG": tag, "SOURCE": source},
                capture_output=True,
            ).returncode == 0

        for source in ("push_ref", "version_file_fallback", "dispatch_input"):
            self.assertTrue(accepts("v2.2653.0", source))
            self.assertFalse(accepts("v0.2653.0", source))
            self.assertFalse(accepts("v2.2654.0", source))
            self.assertFalse(accepts("v2.2653.01", source))
            self.assertFalse(accepts("v0.4.0", source))

        self.assertTrue(accepts("v1.261128.2", "dispatch_input"))
        self.assertFalse(accepts("v1.261399.0", "dispatch_input"))
        self.assertFalse(accepts("v1.261128.2", "push_ref"))
        self.assertFalse(accepts("v1.261128.2", "version_file_fallback"))

    def test_tap_metadata_keeps_the_newest_releases(self) -> None:
        with tempfile.TemporaryDirectory() as tmpdir:
            fake_gh = Path(tmpdir) / "gh"
            fake_gh.write_text(
                "#!/bin/sh\nprintf '%s\\n' v0.4.0 v1.261128.2 v2.2653.0 v1.260424.0 v2.2653.10 v2.2701.0 latest\n",
                encoding="utf-8",
            )
            fake_gh.chmod(0o755)

            result = subprocess.run(
                ["python3", "-c", python_block("Build Homebrew release metadata")],
                env={
                    **os.environ,
                    "PATH": f"{tmpdir}{os.pathsep}{os.environ['PATH']}",
                    "RELEASE_ASSET_NAME": "kmsg-macos-universal",
                    "GITHUB_REPOSITORY": "channprj/kmsg",
                },
                capture_output=True,
                text=True,
            )

        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(
            result.stdout.split(),
            ["v2.2701.0", "v2.2653.10", "v2.2653.0", "v1.261128.2", "v1.260424.0", "v0.4.0"],
        )

    def test_tap_sync_runs_the_workflow_commit_script(self) -> None:
        workflow = WORKFLOW_PATH.read_text(encoding="utf-8")
        self.assertIn('git show "$GITHUB_SHA:tools/sync_homebrew_tap.py"', workflow)
        self.assertNotIn("python3 tools/sync_homebrew_tap.py", workflow)

    def test_tap_sync_secret_is_required(self) -> None:
        workflow = WORKFLOW_PATH.read_text(encoding="utf-8")
        match = re.search(
            r"- name: Check Homebrew tap sync configuration\n(?P<body>.*?)(?:\n\s*- name:|\Z)",
            workflow,
            re.DOTALL,
        )
        self.assertIsNotNone(match, "tap sync configuration step is missing")
        body = match.group("body")

        self.assertIn("exit 1", body)
        self.assertNotIn("enabled=false", body)
        self.assertNotIn("Skipping Homebrew formula sync", body)

    def test_release_workflow_writes_tap_sync_summary(self) -> None:
        workflow = WORKFLOW_PATH.read_text(encoding="utf-8")
        self.assertIn("GITHUB_STEP_SUMMARY", workflow)
        self.assertIn("Homebrew tap sync", workflow)


if __name__ == "__main__":
    unittest.main()
