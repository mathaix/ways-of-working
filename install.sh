#!/usr/bin/env bash
# Adds the template to a repo: ./install.sh path/to/repo
# Never overwrites a file. Running it again changes nothing that is already there.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)/template"
repo="$(cd "${1:?Usage: ./install.sh path/to/repo}" && pwd)"
git -C "$repo" rev-parse --git-dir >/dev/null 2>&1 || { echo "$repo is not a git repository." >&2; exit 1; }

(cd "$here" && find . -type f | sed 's#^\./##' | sort) | while IFS= read -r f; do
  if [ -e "$repo/$f" ] || [ -L "$repo/$f" ]; then echo "kept   $f"; continue; fi
  mkdir -p "$repo/$(dirname "$f")"
  cp -p "$here/$f" "$repo/$f"
  echo "added  $f"
done

# Claude Code reads .claude/skills, so link each skill there instead of copying it.
mkdir -p "$repo/.claude/skills"
for skill in "$here"/.agents/skills/*/; do
  name="$(basename "$skill")"; link="$repo/.claude/skills/$name"
  if [ -e "$link" ] || [ -L "$link" ]; then echo "kept   .claude/skills/$name"; continue; fi
  ln -s "../../.agents/skills/$name" "$link"
  echo "added  .claude/skills/$name"
done

append() { # file, text that shows it is already there, content
  if grep -qsF "$2" "$repo/$1"; then echo "kept   $1"; return; fi
  if [ -s "$repo/$1" ]; then printf '\n' >> "$repo/$1"; fi
  printf '%s\n' "$3" >> "$repo/$1"
  echo "edited $1"
}
append AGENTS.md "ways-of-working:start" "$(cat "$here/.ways/AGENTS.section.md")"
append CLAUDE.md "@AGENTS.md" "@AGENTS.md"
append Makefile ".ways/ways.mk" "include .ways/ways.mk"
echo "Done. Review with git diff, then try: make flow"
