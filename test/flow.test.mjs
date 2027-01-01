import { test } from "node:test";
import assert from "node:assert/strict";
import { measure, workingHours } from "../template/.ways/flow.mjs";
import { activity } from "../template/.ways/daily.mjs";

const pr = (number, more = {}) => ({ number, title: "t", url: "u", author: { login: "a" }, state: "OPEN", isDraft: false, createdAt: "2026-12-28T00:00:00Z", mergedAt: null, mergeable: "MERGEABLE", reviews: [], reviewRequests: [], ...more });
const review = (login, authorAssociation = "MEMBER") => ({ author: { login }, authorAssociation, submittedAt: "2026-12-28T06:00:00Z" });
const now = "2026-12-30T00:00:00Z";

test("weekends do not count as waiting", () => {
  assert.equal(workingHours("2027-01-01T12:00:00Z", "2027-01-04T12:00:00Z"), 24); // Friday noon to Monday noon
  assert.equal(workingHours("2027-01-02T00:00:00Z", "2027-01-03T12:00:00Z"), 0);
});

test("only a teammate's review stops a pull request being overdue", () => {
  const r = measure([pr(1), pr(2, { reviews: [review("b")] }), pr(3, { reviews: [review("a")] }), pr(4, { reviews: [review("bot", "NONE")] }), pr(5, { isDraft: true }), pr(6, { createdAt: "2026-12-29T12:00:00Z" })], now);
  assert.deepEqual(r.overdue.map((p) => p.number), [1, 3, 4]);
  assert.equal(r.medianHoursToFirstReview, 6);
});

test("no pull requests gives no numbers instead of failing", () => {
  const r = measure([], now);
  assert.equal(r.medianHoursToMerge, null);
  assert.deepEqual(r.overdue, []);
});

test("a daily summary credits the builder and the merger separately, and only for the days asked", () => {
  const at = (day) => new Date(2026, 11, day, 12).toISOString();
  const people = activity([
    pr(1, { createdAt: at(28), mergedAt: at(30), mergedBy: { login: "b" }, reviews: [{ author: { login: "b" }, submittedAt: at(30) }, { author: { login: "a" }, submittedAt: at(30) }] }),
    pr(2, { createdAt: at(30) }),
  ], "2026-12-30", "2026-12-30");
  assert.deepEqual(Object.fromEntries(people), { a: ["opened #2 t"], b: ["merged (by a) #1 t", "reviewed #1 t"] });
});

test("a pull request title cannot add lines to the summary or run on", () => {
  const title = `a\u001b[2J\nDone:\u2028${"x".repeat(500)}`;
  const [line] = activity([pr(1, { title, createdAt: new Date(2026, 11, 30, 12).toISOString() })], "2026-12-30", "2026-12-30").get("a");
  assert.doesNotMatch(line, /[\p{C}\p{Zl}\p{Zp}]/u);
  assert.ok(line.length < 140);
});
