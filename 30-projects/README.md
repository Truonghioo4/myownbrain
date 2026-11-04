# 30-projects/ — Project workspaces

One file (or one folder) per project you actively work on. This is your **canonical context dump** per project so you and Claude can pick up cold without re-explaining everything.

## When to use a file vs a folder

- **File** (`30-projects/acme-feature-x.md`) — small / short-lived projects, < 1 month, no docs/assets.
- **Folder** (`30-projects/acme-feature-x/`) — anything bigger: stick the index in `30-projects/acme-feature-x/README.md` and add subfolders for `specs/`, `research/`, `decisions/`, `assets/`.

## Conventions

- Filename: kebab-case product/feature name. No dates in the name — projects evolve.
- Always include: Status, Owner, Started, Goal, Why now, Open questions.
- Link to Trello board, repo, PRD, and key people with `[[wiki-style]]` links.
- Use the template at `90-reference/templates/project.md`.

## Archival

When a project is shipped or killed:

- Mark frontmatter `status: shipped` or `status: killed`.
- Write a short retro in `50-learning/` (what worked, what didn't, what would I do differently).
- Leave the file here — searchable history > deleted clutter.

## Why this folder matters

When you context-switch back to a project after weeks away, this file gets you running in 2 minutes instead of 30. It also lets Claude give grounded answers about the project instead of guessing.
