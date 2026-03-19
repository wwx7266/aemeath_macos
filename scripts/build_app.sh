#!/bin/zsh
set -euo pipefail

cd "$(dirname "$0")/.."

PYTHON_BIN="${PYTHON_BIN:-./.venv-pkg/bin/python}"

if [ ! -x "$PYTHON_BIN" ]; then
  echo "Missing packaging interpreter: $PYTHON_BIN" >&2
  exit 1
fi

rm -rf build dist
./scripts/build_icon.sh
"$PYTHON_BIN" ./scripts/patch_py2app.py

PYPROJECT_MOVED=0
if [ -f pyproject.toml ]; then
  mv pyproject.toml pyproject.toml.bak
  PYPROJECT_MOVED=1
fi

cleanup() {
  if [ "$PYPROJECT_MOVED" -eq 1 ] && [ -f pyproject.toml.bak ]; then
    mv pyproject.toml.bak pyproject.toml
  fi
}
trap cleanup EXIT

"$PYTHON_BIN" setup_py2app.py py2app
"$PYTHON_BIN" ./scripts/trim_app_bundle.py dist/Ameath.app
echo "Built: dist/Ameath.app"
