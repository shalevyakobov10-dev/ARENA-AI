#!/bin/bash
# מתקין תלויות בסשן ענן של Claude Code. במחשב מקומי לא עושה דבר.
set -euo pipefail
[ "${CLAUDE_CODE_REMOTE:-}" = "true" ] || exit 0
cd "${CLAUDE_PROJECT_DIR:-$(dirname "$0")/../..}"

# התקנה רק אם קובץ תלויות השתנה מאז ההתקנה המוצלחת האחרונה
hashes=.venv/.session-start.sha256
if ! sha256sum --check --status "$hashes" 2>/dev/null; then
  rm -f "$hashes"
  python3.12 -m venv .venv
  .venv/bin/python -m pip install -q -r requirements.txt -e .
  sha256sum .claude/hooks/session-start.sh requirements.txt pyproject.toml > "$hashes"
fi

# python ו-pytest של הסשן יהיו מתוך .venv
if [ -n "${CLAUDE_ENV_FILE:-}" ]; then
  printf 'export PATH="%s/.venv/bin:$PATH"\n' "$PWD" >> "$CLAUDE_ENV_FILE"
fi
