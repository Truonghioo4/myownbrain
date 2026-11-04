# 70-decisions/ — Decision log

One file per **load-bearing decision** — a choice that future-you (or future-team) will need to understand and possibly revisit. Every entry MUST capture **WHY** and the **tradeoffs**.

## What counts as a decision

- Architecture / tooling choice (e.g. Bun over Node, Firebase over Postgres).
- Process change (e.g. "we will not merge without 1 review").
- Product call (e.g. ship feature X behind flag, kill feature Y).
- Hiring / firing / role assignment.

## What does NOT count

- Trivial preferences you can change in 5 minutes.
- Implementation details that don't outlive a sprint.

## Conventions

- Filename: `YYYY-MM-DD-<short-name>.md` (e.g. `2026-05-20-bun-over-node.md`).
- Required sections: Context, Decision, **Why**, **Tradeoffs / what we gave up**, Reversibility, Owner.
- Don't edit the decision after the fact — append a new entry that supersedes it and link.

## Why this folder matters

Decisions silently rot. Six months later, no one remembers why "we chose X". You revisit, lose two days, often pick the same X again for different reasons. Writing it down kills that loop.
