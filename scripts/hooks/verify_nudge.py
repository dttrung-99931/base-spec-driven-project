#!/usr/bin/env python3
"""Claude Code hook: remind once when a turn ends with app edits that verify.sh has not checked.

  mark   PostToolUse (Edit|Write|MultiEdit): remember that this session edited app source
  stop   Stop: block once and ask for verify.sh, then stay quiet until the next edit

A green full `scripts/verify.sh` removes the marker. Edits made through Bash are not seen.
"""
import json
import os
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from check_specs import NOT_APP  # noqa: E402

ROOT = Path(os.environ.get("CLAUDE_PROJECT_DIR") or Path(__file__).resolve().parents[2]).resolve()
MARKER = ROOT / "artifacts" / "proofs" / ".verify-nudge-pending"


def main():
    event = json.load(sys.stdin)
    session = event.get("session_id", "")
    if sys.argv[1] == "mark":
        raw = (event.get("tool_input") or {}).get("file_path")
        if not raw:
            return 0
        try:
            name = (ROOT / raw).resolve().relative_to(ROOT).as_posix()
        except ValueError:
            return 0
        if not name.startswith(NOT_APP) and not ("/" not in name and name.endswith(".md")):
            MARKER.parent.mkdir(parents=True, exist_ok=True)
            MARKER.write_text(session)
        return 0
    if event.get("stop_hook_active") or not MARKER.is_file() or MARKER.read_text() != session:
        return 0
    MARKER.unlink()
    print("App source was edited but scripts/verify.sh has not passed since. Run it now, or tell the "
          "user plainly that the change is unverified and why.", file=sys.stderr)
    return 2


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (ValueError, OSError, IndexError):
        sys.exit(0)  # a broken hook must not block work
