#!/usr/bin/env bash
# Installs into a repo that already has its own files, twice, and checks nothing of theirs is lost.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
repo="$(mktemp -d)"; trap 'rm -rf "$repo"' EXIT
git -C "$repo" init -q
mkdir -p "$repo/.agents/skills/verify"
echo mine > "$repo/.agents/skills/verify/SKILL.md"
printf 'hello:\n\t@echo hello\n' > "$repo/Makefile"
echo "# My rules" > "$repo/AGENTS.md"
"$root/install.sh" "$repo" >/dev/null
[ "$(cat "$repo/.agents/skills/verify/SKILL.md")" = mine ]
head -1 "$repo/AGENTS.md" | grep -qx "# My rules"
[ "$(make -s -C "$repo" hello)" = hello ]
[ "$(make -s -C "$repo")" = hello ]
make -n -C "$repo" flow | grep -q flow.mjs
grep -q '^name: ticket$' "$repo/.claude/skills/ticket/SKILL.md"
snap() { (cd "$repo" && find . -path ./.git -prune -o -type f -print0 | sort -z | xargs -0 shasum); }
before="$(snap)"; "$root/install.sh" "$repo" >/dev/null; [ "$before" = "$(snap)" ]
# Update: committed shared files are refreshed, uncommitted edits and skills are not.
g() { git -C "$repo" -c user.name=t -c user.email=t@example.com "$@"; }
echo "# old" > "$repo/.ways/flow.mjs"; echo "# old" > "$repo/.agents/skills/ticket/SKILL.md"
g add -A; g commit -qm old
echo "# my edit" > "$repo/.ways/daily.mjs"
"$root/install.sh" "$repo" >/dev/null
cmp -s "$root/template/.ways/flow.mjs" "$repo/.ways/flow.mjs"
[ "$(cat "$repo/.ways/daily.mjs")" = "# my edit" ]
[ "$(cat "$repo/.agents/skills/ticket/SKILL.md")" = "# old" ]
[ "$(cat "$repo/.agents/skills/verify/SKILL.md")" = mine ]
if "$root/install.sh" "$(mktemp -d)" 2>/dev/null; then echo "installed outside git"; exit 1; fi
echo "install: ok"
