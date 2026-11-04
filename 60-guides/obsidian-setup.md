---
type: guide
created: 2026-05-28
tags: [obsidian, setup, vault]
---

# Obsidian setup for your brain folder

> **MyOwnBrain:** `my-brain/` trong guide này = `~/Workspaces/MyOwnBrain`. `.obsidian/` đã được
> gitignore. Phần "sync qua git" bên dưới: theo ghi chú đầu `60-guides/sync-setup.md`, không auto-sync.

## Goal

Open your `my-brain/` as an Obsidian vault so you can:

- Navigate notes with backlinks, graph view, quick switcher
- Auto-create daily notes from the template
- Sync with Git (mobile + desktop + openclaw)
- Search across all notes instantly

## Prerequisites

- Obsidian installed: <https://obsidian.md/download>
- Git installed locally (`git --version`)
- Your `my-brain/` folder cloned somewhere (e.g. `~/my-brain/`)

---

## Step 1 — Open the folder as a vault

1. Launch Obsidian.
2. Click **Open another vault** → **Open folder as vault**.
3. Pick `~/my-brain/`.
4. Trust the author when prompted (it's your own folder).

You should now see the sidebar with `00-inbox/`, `10-daily/`, `30-projects/`, etc.

## Step 2 — Configure core settings

**Settings → Files & Links:**

- Default location for new notes: **In the folder specified below**
  - New file location: `00-inbox`
- Use `[[Wikilinks]]`: **on**
- Detect all file extensions: **on**
- Automatically update internal links: **on**

**Settings → Editor:**

- Default view for new tabs: **Editing view** (or Live preview if you prefer)
- Show line numbers: optional
- Strict line breaks: **off**

**Settings → Appearance:**

- Theme: pick anything. Minimal and Things are popular.
- Translucent window: off (faster).

## Step 3 — Enable core plugins

**Settings → Core plugins** — turn on:

- **Daily notes**
- **Templates**
- **Backlinks**
- **Outgoing links**
- **Graph view**
- **Quick switcher**
- **Search**
- **Tag pane**
- **File recovery**
- **Outline**

Disable the rest unless you have a reason.

## Step 4 — Configure Daily notes

**Settings → Daily notes:**

- Date format: `YYYY-MM-DD`
- New file location: `10-daily`
- Template file location: `90-reference/templates/daily.md`
- Open daily note on startup: **on**

Now `Cmd/Ctrl+P` → **Open today's daily note** creates `10-daily/YYYY-MM-DD.md` from the template.

## Step 5 — Configure Templates

**Settings → Templates:**

- Template folder location: `90-reference/templates`

To insert: open a new note → `Cmd/Ctrl+P` → **Insert template** → pick `meeting`, `decision`, `project`, `person`, or `todo`.

## Step 6 — Install community plugins

**Settings → Community plugins** → Turn on community plugins → Browse, install, enable:

| Plugin | Why |
|---|---|
| **Obsidian Git** | Auto-pull / auto-commit / auto-push — keeps Mac + mobile + openclaw in sync |
| **Templater** _(optional)_ | Power user templates with JS / date injection |
| **Dataview** _(optional)_ | Query your vault like a database (tables of TODOs, decisions) |
| **Tag Wrangler** _(optional)_ | Rename / merge tags safely |
| **Advanced URI** _(optional)_ | Deep-link from Trello / Slack to specific notes |

## Step 7 — Configure Obsidian Git

**Settings → Obsidian Git:**

- Vault backup interval (minutes): `30`
- Auto pull interval (minutes): `5`
- Commit message: `vault backup: {{date}}`
- Pull on startup: **on**
- Push on commit: **on**

If your vault is a sub-repo (nested git), Obsidian Git operates on the *current* repo at the vault root — confirm with `Cmd/Ctrl+P` → **Obsidian Git: Open source control view**.

## Step 8 — Verify it's working

```bash
# In your terminal
cd ~/my-brain
git log --oneline | head -5   # see recent commits
```

In Obsidian:

- `Cmd/Ctrl+O` → opens Quick switcher → start typing a filename.
- `Cmd/Ctrl+P` → **Open today's daily note** → confirms daily template renders.
- Open a meeting sample → `[[name]]` links should resolve.
- Open **Graph view** → you should see clusters: people, projects, daily notes.

---

## Wiki-link convention

Everywhere in your vault, link people and projects with `[[name]]`:

- `[[drake-quach]]` → links to `90-reference/people/drake-quach.md`
- `[[acme-feature-x]]` → links to `30-projects/acme-feature-x.md`

Obsidian auto-completes when you type `[[`. Backlinks panel shows who references the current note.

## Folder conventions recap

| Folder | What |
|---|---|
| `00-inbox/` | Raw captures, promote weekly |
| `01-to-do/` | Active TODOs |
| `10-daily/` | Daily notes (auto-created) |
| `20-meetings/` | Meeting notes |
| `30-projects/` | Project workspaces |
| `50-learning/` | Lessons, retros, extracts |
| `60-guides/` | How-to guides (this folder) |
| `70-decisions/` | Decision log |
| `90-reference/people/` | One file per person |
| `90-reference/templates/` | Note templates (Obsidian reads from here) |

## Mobile

- Install Obsidian on iOS / Android.
- Clone the vault using **Working Copy** (iOS) or **MGit** (Android).
- Point Obsidian Mobile at the cloned folder.
- Enable Obsidian Git on mobile (community plugins → install → same config).

Sync flow: Mac edits → push → mobile pulls → mobile edits → push → Mac pulls. Conflicts are rare if Auto-pull is short (5 min).

---

## Troubleshooting

**Daily template doesn't render.**
- Confirm `Settings → Daily notes → Template file location` points to `90-reference/templates/daily.md` (no `.md` extension needed in some Obsidian versions — try both).

**`[[wiki-links]]` show as plain text.**
- `Settings → Files & Links → Use [[Wikilinks]]` must be **on**.

**Git plugin pull conflicts.**
- Resolve manually in the terminal: `cd ~/my-brain && git status` → fix conflicts → commit.
- Lower the **Vault backup interval** to reduce conflict odds across devices.

**Graph view is overwhelming.**
- Settings inside Graph view → filter by tag or path. Start with `path:30-projects/` to see only projects.

---

## Optional power moves

- **Templater + dynamic dates** — write `<% tp.date.now("YYYY-MM-DD") %>` inside templates for auto date injection.
- **Dataview daily summary** — drop a Dataview block in your daily note that lists "decisions made this week" or "open TODOs".
- **Workspaces** — `Settings → Core plugins → Workspaces` lets you save layouts (e.g. "Planning mode" with daily + to-do open).

## Why this setup

- **Plain markdown** — your notes outlive Obsidian. Read by Claude, Zed, VS Code, GitHub, anything.
- **Git for sync** — survives Obsidian Sync subscription cancellations and works across openclaw, Mac, mobile.
- **Wiki-links** — your vault becomes a graph that Claude can traverse.
- **Templates** — low-friction capture = more capture = better future-you.

Don't over-customize. The defaults above carry 95% of the value.
