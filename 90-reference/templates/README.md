# 90-reference/templates/ — File templates

Templates you can copy when creating a new note. Keep these short — long templates discourage capture.

## Available templates

| File | Use when |
|---|---|
| `daily.md` | Starting your daily note in `10-daily/` |
| `meeting.md` | Logging a meeting in `20-meetings/` |
| `decision.md` | Recording a load-bearing decision in `70-decisions/` |
| `project.md` | Starting a project workspace in `30-projects/` |
| `person.md` | Adding someone to `90-reference/people/` |
| `todo.md` | Drafting a TODO in `01-to-do/` (if used) |

## How to use

If your editor supports templates (Obsidian, Zed, VS Code with snippets), point it at this folder. Otherwise, copy + paste:

```bash
cp 90-reference/templates/daily.md 10-daily/$(date +%F).md
```

## Editing templates

- Keep frontmatter minimal — only fields you'll actually fill.
- Keep section headers stable across templates so you can grep across the vault.
- If a template grows past one screen, you're putting structure in the wrong place.
