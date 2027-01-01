#!/usr/bin/env bash
# Runs the ticket commands against a stand-in `linear` that prints its arguments, one per line.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/bin" "$tmp/repo" && git -C "$tmp/repo" init -q -b feat/x && "$root/install.sh" "$tmp/repo" >/dev/null
printf '#!/usr/bin/env bash\nprintf "[%%s]" "$@"; echo\n' > "$tmp/bin/linear"; chmod +x "$tmp/bin/linear"
export PATH="$tmp/bin:$PATH"
m() { make -s -C "$tmp/repo" "$@"; }
is() { [ "$1" = "$2" ] || { echo "expected $2"; echo "got      $1"; exit 1; }; }
is "$(m ticket ID=ENG-42)" "[issue][view][ENG-42]"
is "$(m ticket-state ID=ENG-42 STATE='In Review')" "[issue][update][ENG-42][--state][In Review]"
is "$(m ticket-note ID=ENG-42 FILE=n.md)" "[issue][comment][add][ENG-42][--body-file][n.md]"
# Text from a person must stay text, never run as a command.
is "$(TITLE='a"; touch pwned; $(touch pwned)' m ticket-new LABEL=bug FILE=t.md)" '[issue][create][--title][a"; touch pwned; $(touch pwned)][--label][bug][--description-file][t.md]'
is "$(m ticket-new TITLE='$(shell touch pwned)' LABEL=bug FILE=t.md)" '[issue][create][--title][$(shell touch pwned)][--label][bug][--description-file][t.md]'
[ ! -e "$tmp/repo/pwned" ]
if m ticket 2>/dev/null; then echo "ran without an ID"; exit 1; fi
git init -q --bare "$tmp/remote"; git -C "$tmp/repo" remote add origin "$tmp/remote"
git -C "$tmp/repo" -c user.name=t -c user.email=t@example.com commit -q --allow-empty -m t
is "$(m push ID=ENG-42 FILE=p.md 2>/dev/null | tail -1)" "[issue][gh][pr][ENG-42][--body-file][p.md][--][--head][feat/x]"
git -C "$tmp/remote" rev-parse -q --verify feat/x >/dev/null
echo "commands: ok"
