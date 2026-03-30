from pathlib import Path
import json

MODULES_ROOT = Path(__file__).resolve().parents[4] / "modules"


def discover_modules() -> list[dict]:
    manifests: list[dict] = []
    if not MODULES_ROOT.exists():
        return manifests

    for module_dir in MODULES_ROOT.iterdir():
        manifest_path = module_dir / "manifest.json"
        if module_dir.is_dir() and manifest_path.exists():
            manifests.append(json.loads(manifest_path.read_text(encoding="utf-8")))
    return manifests
