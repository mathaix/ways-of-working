# Ways of working. Included by the Makefile. Needs Node 20+ and a signed-in GitHub CLI.
.PHONY: flow daily daily-draft
export WHO DAY SINCE AGENT AGENT_CMD

# How long pull requests wait, and which reviews are overdue
flow:
	@node .ways/flow.mjs

# Facts for a daily summary: [WHO=login|team] [DAY=YYYY-MM-DD] [SINCE=YYYY-MM-DD]
daily:
	@node .ways/daily.mjs

# The same, written up by an agent: AGENT=claude|codex
daily-draft:
	@bash .ways/daily-draft.sh
