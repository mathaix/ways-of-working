// How long pull requests wait, and which reviews are overdue. Read-only. Run with `make flow`.
// measure() is pure so it can be tested; the bottom of the file feeds it from the gh CLI.
import { execFileSync } from "node:child_process";
import { fileURLToPath } from "node:url";

const HOUR = 3_600_000;
const TEAM = new Set(["OWNER", "MEMBER", "COLLABORATOR"]);
export const OVERDUE_HOURS = 24; // one working day

/** Hours between two times, leaving out Saturday and Sunday (UTC). ponytail: public holidays still count. */
export const workingHours = (from, to) => {
  let total = 0;
  for (let at = +new Date(from), end = +new Date(to); at < end; ) {
    const day = new Date(at);
    const next = Math.min(end, Date.UTC(day.getUTCFullYear(), day.getUTCMonth(), day.getUTCDate() + 1));
    if (day.getUTCDay() % 6) total += next - at;
    at = next;
  }
  return total / HOUR;
};

const median = (values) => {
  const v = [...values].sort((a, b) => a - b), mid = v.length >> 1;
  return v.length ? (v.length % 2 ? v[mid] : (v[mid - 1] + v[mid]) / 2) : null;
};
const hours = (from, to) => (new Date(to) - new Date(from)) / HOUR;

export function measure(prs, now) {
  // A review counts only when a teammate other than the author gave it, so bots and self-comments do not.
  const reviews = (pr) => pr.reviews.filter((r) => r.submittedAt && r.author?.login !== pr.author.login && TEAM.has(r.authorAssociation));
  const merged = prs.filter((pr) => pr.mergedAt);
  const open = prs.filter((pr) => pr.state === "OPEN" && !pr.isDraft);
  const first = prs.filter((pr) => reviews(pr).length).map((pr) => hours(pr.createdAt, reviews(pr).map((r) => r.submittedAt).sort()[0]));
  // ponytail: waits count from when the pull request opened, so time spent as a draft is included.
  const waiting = open.filter((pr) => !reviews(pr).length)
    .map((pr) => ({ number: pr.number, title: pr.title, author: pr.author.login, url: pr.url, asked: pr.reviewRequests.map((r) => r.login ?? r.name ?? r.slug), conflicts: pr.mergeable === "CONFLICTING", hours: Math.round(workingHours(pr.createdAt, now)) }))
    .sort((a, b) => b.hours - a.hours);
  return {
    open: open.length,
    merged: merged.length,
    mergedWithReview: merged.filter((pr) => reviews(pr).length).length,
    medianHoursToFirstReview: median(first),
    reviewedCount: first.length,
    medianHoursToMerge: median(merged.map((pr) => hours(pr.createdAt, pr.mergedAt))),
    medianOpenDays: median(open.map((pr) => hours(pr.createdAt, now) / 24)),
    overdue: waiting.filter((pr) => pr.hours >= OVERDUE_HOURS),
  };
}

/** The latest 200 pull requests, through the signed-in gh CLI. */
export const fetchPrs = () => JSON.parse(execFileSync("gh", ["pr", "list", "--state", "all", "--limit", "200", "--json", "number,title,url,author,state,isDraft,createdAt,mergedAt,mergedBy,mergeable,reviews,reviewRequests"], { encoding: "utf8", maxBuffer: 64 * 1024 * 1024 }));

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  const prs = fetchPrs();
  const r = measure(prs, new Date());
  if (process.argv.includes("--json")) console.log(JSON.stringify(r, null, 2));
  else {
    const n = (v, unit) => (v === null ? "none yet" : `${v.toFixed(1)} ${unit}`);
    console.log(`Pull requests (latest ${prs.length})
  Open, not draft               ${r.open}
  Typical age of an open one    ${n(r.medianOpenDays, "days")}
  Typical wait to first review  ${n(r.medianHoursToFirstReview, "hours")} (only the ${r.reviewedCount} that got one)
  Typical time to merge         ${n(r.medianHoursToMerge, "hours")}
  Merged with a teammate review ${r.mergedWithReview} of ${r.merged}

Review overdue (over one working day): ${r.overdue.length}`);
    for (const pr of r.overdue) console.log(`  #${pr.number}  ${(pr.hours / 24).toFixed(1)} working days  ${pr.author}  asked: ${pr.asked.join(", ") || "nobody"}${pr.conflicts ? "  CONFLICTS" : ""}  ${pr.title}`);
  }
}
