# Ways of working with agents and people

A small, open-source way for a team of people and coding agents to work together. Add it to a repo you already have. It works with any agent, because it is only Markdown files and `make` commands.

![Work moves from ticket to spec, build, verify and release, then measure and learn feed the next ticket](docs/images/system.svg)

## Why

One person with a few agents can move fast. Put several of them on a team and everyone has a different style. This gives the team one thing to agree on: what a ticket looks like, when to write a spec, what "done" means, and how a change reaches production.

**People decide what and why. Agents decide how. Someone with fresh eyes checks the result.**

## Install

You need `make`, Node 20 or later and a signed-in [GitHub CLI](https://cli.github.com).

```sh
git clone https://github.com/mathaix/ways-of-working
cd ways-of-working
./install.sh path/to/your/repo
```

Then, in your repo, review with `git diff` and `git status`, try `make flow`, and commit. Your team gets it with their next pull.

The installer copies files and adds a few lines to `AGENTS.md`, `CLAUDE.md` and `Makefile`. It installs no software, commits nothing and never overwrites your own files.

The ticket commands also need the [Linear CLI](https://github.com/schpet/linear-cli), a community project. For Jira, GitHub Issues or a todo list, change those lines in `.ways/ways.mk`.

## A day with it

| Step | Run, or ask your agent |
|---|---|
| See what is on your plate | `make plate` |
| Write a ticket | "Use the ticket skill to write this up" |
| Pull a ticket | `make ticket ID=ENG-42` |
| Write a spec, only if a wrong turn is costly | Copy `docs/specs/TEMPLATE.md` |
| Prove it works | "Use the verify skill" |
| Push and open a linked pull request | `make push ID=ENG-42 FILE=proof.md` |
| Share what you did | `make daily`, or `make daily-draft AGENT=claude` |
| Find what is waiting | `make flow` |
| Learn from your own sessions | "Use the retro skill on this week" |

A ticket has one shape, whatever the work is:

```
Title: Staging has its own database
Label: Chore
What: Create a separate database for staging.
Why: Staging shares one with development, so tests overwrite each other.
Done when:
- Staging reads and writes only to the new database
- The setup is a script, and running it twice does no harm
```

## Templates

| Template | Asks for | Where |
|---|---|---|
| Ticket | What, why, done when | [`ticket` skill](template/.agents/skills/ticket/SKILL.md) |
| Spec | User requirements, architecture, how to verify | [`docs/specs/TEMPLATE.md`](template/docs/specs/TEMPLATE.md) |
| Verification | What was checked, what it showed, what was not checked | [`verify` skill](template/.agents/skills/verify/SKILL.md) |
| Daily note | Done, next, blocked, notes | [`daily` skill](template/.agents/skills/daily/SKILL.md) |

Each template lives in one place, so there is one file to change when your team agrees on something different.

## Skills and a Makefile

![The Makefile holds steps with one right answer, skills hold the judgment, and the skill calls the command](docs/images/skills-and-makefile.svg)

| Skill | What it does |
|---|---|
| `ticket` | Writes and updates tickets, and shows what is on your plate |
| `verify` | Gathers functional, non-functional and documentation evidence |
| `daily` | Writes a 60-word note, and answers "what did the team work on?" |
| `retro` | Finds friction and good habits in your own sessions, privately |

| Command | What it does |
|---|---|
| `make plate` | My open tickets, and the reviews that are waiting |
| `make ticket`, `ticket-new`, `ticket-state`, `ticket-note` | Read, create, move and comment on tickets |
| `make push` | Pushes the branch and opens a pull request linked to its ticket |
| `make flow` | How long pull requests wait, and which reviews are overdue |
| `make daily` | What you did today. `WHO=team` covers everyone |
| `make daily-draft AGENT=claude` | The same, written up by an agent. `codex` works too. It never posts |

Skills live in `.agents/skills/`, which Codex reads. Claude Code gets links to the same files. Any other agent can be pointed at them.

## The path to production

![A change moves from branch to main to staging to production, with checks and an approval, and can roll back to the last good version](docs/images/release-path.svg)

This is the practice to aim for. The template does not include a pipeline, because that depends on where you run things. It adds one rule: changes reach production only through yours. Enforce that with permissions, not only with words.

## What is tested

| Part | State |
|---|---|
| `make flow`, `daily`, `daily-draft` | Used on real pull requests |
| Installer | Automated tests |
| Ticket commands and `make push` | Tested against a stand-in, not yet a live Linear workspace |
| `verify` and `retro` skills | Written, not yet used on real work |

## Update

Pull this repo and run `./install.sh` again. It refreshes the shared files in `.ways/`, so keep your own commands in your `Makefile`. It leaves your skills, your spec template and any uncommitted changes alone, and tells you which ones differ.

## Make it yours

Read it with your team, argue about it, and change what does not fit. Later changes go through a pull request, like any other code.

Keep it small. Before adding a rule, try removing a step, writing a test or adding a command.

## Credits

- [Specflow](https://www.specflow.com/) by SpecStory: plan before prompting, and keep refining the intent
- [Elephant-Goldfish Model](https://github.com/google/elephant-goldfish-model) by Google: design with context, review without it
- [FreeHand](https://github.com/microsoft/FreeHand) by Microsoft: leave the decisions to a capable model
- [Claramap Builder](https://github.com/mathaix/claramap-builder): one way to do the build step with Claude Code. Its `/improve-workflow` goes deeper than `retro`

This is an independent template. It includes no code from those projects except ideas its author first used in Claramap Builder, and none of them endorse it.

## Contribute

Run `make test` before sending a change. [MIT licensed](LICENSE).
