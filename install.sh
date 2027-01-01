#!/usr/bin/env bash
# Adds the template to a repo, or updates it: ./install.sh path/to/repo
# Updates only the shared files in .ways/, and only when your copy is committed, so Git can bring it back.
# Skills, the spec template and your own files are never overwritten.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)/template"
repo="$(cd "${1:?Usage: ./install.sh path/to/repo}" && pwd)"
git -C "$repo" rev-parse --git-dir >/dev/null 2>&1 || { echo "$repo is not a git repository." >&2; exit 1; }

(cd "$here" && find . -type f | sed 's#^\./##' | sort) | while IFS= read -r f; do
  if [ -e "$repo/$f" ] || [ -L "$repo/$f" ]; then
    if cmp -s "$here/$f" "$repo/$f"; then echo "same   $f"; continue; fi
    case "$f" in
      .ways/*)
        if [ ! -L "$repo/$f" ] && git -C "$repo" ls-files --error-unmatch -- "$f" >/dev/null 2>&1 &&
          git -C "$repo" diff --quiet HEAD -- "$f" 2>/dev/null; then
          cp -p "$here/$f" "$repo/$f"; echo "updated $f"
        else echo "kept   $f (commit your changes to it, then run this again to update)"; fi ;;
      *) echo "kept   $f (yours differs from the template)" ;;
    esac
    continue
  fi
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
