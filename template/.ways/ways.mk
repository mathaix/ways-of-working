# Ways of working. Included by the Makefile. Needs Node 20+ and a signed-in GitHub CLI.
# Ticket commands use the Linear CLI (github.com/schpet/linear-cli). Another tracker? Change those lines only.
.PHONY: plate ticket ticket-new ticket-state ticket-note push flow daily daily-draft
export WHO DAY SINCE AGENT AGENT_CMD
# Ticket text stays text: make must not expand a $(...) inside it.
override ID := $(value ID)
override TITLE := $(value TITLE)
override LABEL := $(value LABEL)
override FILE := $(value FILE)
override STATE := $(value STATE)
export ID TITLE LABEL FILE STATE

# My open tickets, then the reviews that are waiting
plate:
	@linear issue mine
	@node .ways/flow.mjs

# Read one ticket: ID=ENG-42
ticket:
	@linear issue view "$${ID:?Set ID=ENG-42}"

# Create a ticket: TITLE="..." LABEL=feature FILE=ticket.md
ticket-new:
	@linear issue create --title "$${TITLE:?Set TITLE}" --label "$${LABEL:?Set LABEL}" --description-file "$${FILE:?Set FILE}"

# Move a ticket: ID=ENG-42 STATE="In Review"
ticket-state:
	@linear issue update "$${ID:?Set ID=ENG-42}" --state "$${STATE:?Set STATE}"

# Comment on a ticket: ID=ENG-42 FILE=note.md
ticket-note:
	@linear issue comment add "$${ID:?Set ID=ENG-42}" --body-file "$${FILE:?Set FILE}"

# Push this branch and open a pull request linked to its ticket: ID=ENG-42 FILE=proof.md
push:
	@: "$${ID:?Set ID=ENG-42}" "$${FILE:?Set FILE}"
	@git push -u origin HEAD
	@linear issue gh pr "$$ID" --body-file "$$FILE" -- --head "$$(git branch --show-current)"

# How long pull requests wait, and which reviews are overdue
flow:
	@node .ways/flow.mjs

# Facts for a daily summary: [WHO=login|team] [DAY=YYYY-MM-DD] [SINCE=YYYY-MM-DD]
daily:
	@node .ways/daily.mjs

# The same, written up by an agent: AGENT=claude|codex
daily-draft:
	@bash .ways/daily-draft.sh
