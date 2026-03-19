from __future__ import annotations

from pathlib import Path
import site
import sys


RECIPE_RELATIVE = Path("py2app/recipes/tkinter.py")
TARGET_SNIPPET = """def check(cmd, mf):
    m = mf.findNode("_tkinter")
    if m is None:
        return None

    try:
        import _tkinter  # noqa: F401
    except ImportError:
        return None
"""
REPLACEMENT_SNIPPET = """def check(cmd, mf):
    return None
"""


def candidate_paths() -> list[Path]:
    paths: list[Path] = []
    for base in site.getsitepackages():
        paths.append(Path(base) / RECIPE_RELATIVE)
    user_site = site.getusersitepackages()
    if user_site:
        paths.append(Path(user_site) / RECIPE_RELATIVE)
    return paths


def patch_recipe(path: Path) -> bool:
    content = path.read_text()
    if REPLACEMENT_SNIPPET in content:
        return False
    if TARGET_SNIPPET not in content:
        raise RuntimeError(f"Unsupported py2app tkinter recipe format: {path}")
    path.write_text(content.replace(TARGET_SNIPPET, REPLACEMENT_SNIPPET, 1))
    return True


def main() -> int:
    for path in candidate_paths():
        if not path.exists():
            continue
        changed = patch_recipe(path)
        action = "patched" if changed else "already patched"
        print(f"{action}: {path}")
        return 0
    print("py2app tkinter recipe not found", file=sys.stderr)
    return 1


if __name__ == "__main__":
    raise SystemExit(main())
