import argparse
import contextlib
import io
import json
import sys
import tempfile
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

from workflow_development import cli  # noqa: E402


class RegistryTest(unittest.TestCase):
    def test_register_skill_inserts_after_existing_entry(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            registry_path = root / "registry" / "atomic-skills.json"
            registry_path.parent.mkdir(parents=True)
            registry_path.write_text(
                json.dumps(
                    {
                        "workflow": "workflow-agent-development",
                        "atomic_skills": [
                            {"name": "g1-demo", "stage": "G1", "required": True, "description": "demo"},
                            {"name": "g2-demo", "stage": "G2", "required": True, "description": "demo"},
                        ],
                    }
                )
                + "\n",
                encoding="utf-8",
            )
            skill_dir = root / "skills" / "atomic" / "g3-demo"
            skill_dir.mkdir(parents=True)
            (skill_dir / "SKILL.md").write_text("---\nname: g3-demo\n---\n", encoding="utf-8")

            original_registry_path = cli.REGISTRY_PATH
            original_repo_root = cli.REPO_ROOT
            try:
                cli.REGISTRY_PATH = registry_path
                cli.REPO_ROOT = root
                with contextlib.redirect_stdout(io.StringIO()):
                    result = cli.command_register_skill(
                        argparse.Namespace(
                            name="g3-demo",
                            stage="G3",
                            description="demo g3",
                            after="g2-demo",
                            required=True,
                            replace=False,
                        )
                    )
            finally:
                cli.REGISTRY_PATH = original_registry_path
                cli.REPO_ROOT = original_repo_root

            self.assertEqual(result, 0)
            registry = json.loads(registry_path.read_text(encoding="utf-8"))
            self.assertEqual([item["name"] for item in registry["atomic_skills"]], ["g1-demo", "g2-demo", "g3-demo"])


if __name__ == "__main__":
    unittest.main()
