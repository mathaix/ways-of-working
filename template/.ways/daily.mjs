// Drafts a daily summary from GitHub for one person or the team. Read-only. Run with `make daily`.
// activity() is pure so it can be tested. Rules and template: .agents/skills/daily/SKILL.md.
import { execFileSync } from "node:child_process";
import { fileURLToPath } from "node:url";
import { fetchPrs } from "./flow.mjs";

/** The calendar day in this computer's time zone, as YYYY-MM-DD. */
export const localDay = (time) => new Date(time).toLocaleDateString("en-CA");

/** What each person did between two local days, both included: Map of login to lines. */
export function activity(prs, since, day) {
  const people = new Map();
  const add = (login, at, verb, pr) => {
    if (!login || !at || localDay(at) < since || localDay(at) > day) return;
    // Titles are other people's text and may be handed to an agent: one short line, no control characters.
    const line = `${verb} #${pr.number} ${pr.title.replace(/[\p{C}\p{Zl}\p{Zp}]+/gu, " ").slice(0, 120)}`;
    const lines = people.get(login) ?? people.set(login, []).get(login);
    if (!lines.includes(line)) lines.push(line);
  };
  for (const pr of prs) {
    add(pr.author.login, pr.createdAt, "opened", pr);
    add(pr.mergedBy?.login, pr.mergedAt, pr.mergedBy?.login === pr.author.login ? "merged" : `merged (by ${pr.author.login})`, pr);
    for (const r of pr.reviews) if (r.author?.login !== pr.author.login) add(r.author?.login, r.submittedAt, "reviewed", pr);
  }
  return people;
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  const day = process.env.DAY || localDay(new Date());
  const since = process.env.SINCE || day;
  if (![day, since].every((d) => /^\d{4}-\d{2}-\d{2}$/.test(d)) || since > day) {
    console.error("DAY and SINCE are dates like 2027-01-31, and SINCE is not after DAY.");
    process.exit(1);
  }
  const who = process.env.WHO || execFileSync("gh", ["api", "user", "--jq", ".login"], { encoding: "utf8" }).trim();
  const people = activity(fetchPrs(), since, day);
  const shown = who === "team" ? [...people.keys()].sort() : [who];
  if (!shown.length) console.log(`No pull request activity from ${since} to ${day}.`);
  for (const login of shown) {
    const done = people.get(login) ?? ["nothing found in pull requests"];
    console.log(`${login} · ${since === day ? day : `${since} to ${day}`}\nDone:\n${done.map((l) => `  ${l}`).join("\n")}${who === "team" ? "" : "\nNext:\nBlocked:\nNotes:"}\n`);
  }
}
