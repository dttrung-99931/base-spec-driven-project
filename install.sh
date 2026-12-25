#!/usr/bin/env bash
# Link the /base-spec skill for Claude Code, Cursor, and agents that read ~/.agents/skills. Alternative to `npx skills add`.
#   git clone https://github.com/dttrung-99931/base-spec-driven-project ~/.base-spec
#   ~/.base-spec/install.sh
set -euo pipefail

SOURCE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/skills/base-spec"

for folder in "$HOME/.claude/skills" "$HOME/.cursor/skills" "$HOME/.agents/skills"; do
  target="$folder/base-spec"
  if [[ -e "$target" && ! -L "$target" ]]; then
    echo "skipped $target: a copy is already installed there (remove it to use this one)"
    continue
  fi
  mkdir -p "$folder"
  ln -sfn "$SOURCE" "$target"
  echo "linked  $target"
done
echo "Now run /base-spec init [pack] in a project."
