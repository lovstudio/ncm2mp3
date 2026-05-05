#!/usr/bin/env bash
set -euo pipefail

APP_NAME="NCM to MP3"
SERVICE_DIR="$HOME/Library/Services/$APP_NAME.workflow"
SUPPORT_DIR="$HOME/Library/Application Support/lovstudio/ncm-to-mp3"
VENV="$SUPPORT_DIR/venv"
CONVERTER="$SUPPORT_DIR/ncm2mp3.py"
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATE="$REPO_DIR/workflow/document.wflow.template"

OPEN_AUTOMATOR=1
if [[ "${1:-}" == "--no-open" ]]; then
  OPEN_AUTOMATOR=0
fi

find_python() {
  local candidate
  for candidate in /opt/homebrew/bin/python3.12 /usr/local/bin/python3.12 python3.12 python3.11 python3.10; do
    if [[ "$candidate" = /* && -x "$candidate" ]]; then
      printf '%s\n' "$candidate"
      return 0
    fi
    if [[ "$candidate" != /* ]] && command -v "$candidate" >/dev/null 2>&1; then
      command -v "$candidate"
      return 0
    fi
  done
  return 1
}

PYTHON="$(find_python || true)"
if [[ -z "$PYTHON" ]]; then
  if ! command -v brew >/dev/null 2>&1; then
    echo "Python 3.10-3.12 is required. Install Python 3.12 first." >&2
    exit 1
  fi
  brew install python@3.12
  PYTHON="$(brew --prefix python@3.12)/bin/python3.12"
fi

if command -v ffmpeg >/dev/null 2>&1; then
  FFMPEG="$(command -v ffmpeg)"
else
  if ! command -v brew >/dev/null 2>&1; then
    echo "ffmpeg is required. Install ffmpeg first." >&2
    exit 1
  fi
  brew install ffmpeg
  FFMPEG="$(command -v ffmpeg)"
fi

mkdir -p "$SUPPORT_DIR" "$SERVICE_DIR/Contents"
"$PYTHON" -m venv "$VENV"
"$VENV/bin/python" -m pip install --upgrade pip
"$VENV/bin/python" -m pip install --upgrade ncmdump-py
cp "$REPO_DIR/bin/ncm2mp3.py" "$CONVERTER"
chmod +x "$CONVERTER"

"$VENV/bin/python" - "$TEMPLATE" "$SERVICE_DIR/Contents/document.wflow" "$VENV/bin/python" "$CONVERTER" "$FFMPEG" <<'PY'
import pathlib
import sys

template, output, python_path, converter_path, ffmpeg_path = map(pathlib.Path, sys.argv[1:])
content = template.read_text(encoding="utf-8")
content = content.replace("__PYTHON__", str(python_path))
content = content.replace("__CONVERTER__", str(converter_path))
content = content.replace("__FFMPEG__", str(ffmpeg_path))
output.write_text(content, encoding="utf-8")
PY

plutil -lint "$SERVICE_DIR/Contents/document.wflow"
/System/Library/CoreServices/pbs -update || true
killall Finder 2>/dev/null || true

if [[ "$OPEN_AUTOMATOR" -eq 1 ]]; then
  open -a Automator "$SERVICE_DIR" || true
  echo "If the action is not visible in Finder, press Cmd+S in Automator once."
fi

echo "Installed: $SERVICE_DIR"

