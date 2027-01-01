# Ways of working with agents and people

A small template for teams where people and coding agents build together. It adds five rules, four skills and a few `make` commands to a repo you already have.

**People decide what and why. Agents decide how. Someone with fresh eyes checks the result.**

## Install

```sh
git clone https://github.com/mathaix/ways-of-working && cd ways-of-working
./install.sh path/to/your/repo
```

It copies files and adds a few lines to `AGENTS.md`, `CLAUDE.md` and `Makefile`. It installs no software and commits nothing. Review with `git diff`, then commit, so your whole team gets it.

To update, pull this repo and run the same command again. It refreshes the shared scripts and commands in `.ways/`, so put your own commands in your `Makefile`. It never overwrites your skills, your spec template or uncommitted changes, and it tells you which ones differ.

You need `make`, Node 20 or later and a signed-in [GitHub CLI](https://cli.github.com). Ticket commands also need the [Linear CLI](https://github.com/schpet/linear-cli), a community project. For another tracker, change those lines in `.ways/ways.mk`. They are tested against a stand-in, not yet against a live Linear workspace.

## What you get

| | What it does |
|---|---|
| `make plate` | My open tickets, and the reviews that are waiting |
| `make ticket`, `ticket-new`, `ticket-state`, `ticket-note` | Read, create, move and comment on tickets without opening the tracker |
| `make push` | Pushes the branch and opens a pull request linked to its ticket |
| `make flow` | Shows how long pull requests wait and which reviews are overdue |
| `make daily` | Lists what you did today. `WHO=team` covers everyone |
| `make daily-draft AGENT=claude` | Has an agent write it up. `codex` works too. It never posts |
| `ticket` skill | What, why and a "done when" that someone can check |
| `verify` skill | Evidence for function, quality and documents |
| `daily` skill | A 60-word note, and answers to "what did the team work on?" |
| `retro` skill | Learns from your own sessions, privately |
| `docs/specs/TEMPLATE.md` | One page: requirements, design, how to verify |
| `AGENTS.md` section | Five rules |

Skills are plain `SKILL.md` files in `.agents/skills/`, which Codex reads. Claude Code gets links to the same files. Any other agent can be pointed at them.

## How work moves

```
ticket → spec, if a wrong turn is costly → build → fresh review → verify → done
   ↑                                                                      │
   └───────────────────────── measure, retro, fix one thing ──────────────┘
```

## Make it yours

The value is in the agreement, not in these exact answers. Read the template with your team, argue about it, and change what does not fit. Later changes go through a pull request, like any other code.

## Keep it small

Capable agents need goals, boundaries and a way to check their work, not a script. Before adding a rule, try removing a step, writing a test or adding a command. When you do add one, look for one to delete.

Change the list of things that need a person to fit your own risks.

## Credits

- [Specflow](https://www.specflow.com/) by SpecStory: plan before prompting, and keep refining the intent
- [Elephant-Goldfish Model](https://github.com/google/elephant-goldfish-model) by Google: design with context, review without it
- [FreeHand](https://github.com/microsoft/FreeHand) by Microsoft: leave the decisions to a capable model
- [Claramap Builder](https://github.com/mathaix/claramap-builder): scoped work, independent review and learning from past runs

This is an independent template. It includes no code from those projects except ideas its author first used in Claramap Builder, and none of them endorse it.

Claramap Builder is separate. It is one way to do the build step with Claude Code, and its `/improve-workflow` goes deeper than `retro`.

MIT licensed. Run `make test` before sending a change.
