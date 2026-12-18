# harness-retro

Weekly self-improvement loop for the owner's Claude Code harness — Layer 4 of [The Loop](../../../30-projects/the-loop/BRIEF.md) ("the system improving itself"), operationalized.

Reads the owner's own Claude Code session transcripts, finds where they/the agents struggled (tool errors, permission denials, retry loops, corrections, missing capabilities, context-pressure), and proposes 1-3 concrete fixes so the harness gets smarter every week.

## Files

| File | What |
|------|------|
| `SKILL.md` | Skill definition + full workflow (Phase 1 parse → Phase 2 retro → Slack ping → launchd) |
| `parse-transcripts.ts` | Bun. Deterministic preprocessor: streams JSONL, strips noise, redacts secrets, emits compact `.digest.json` of friction signals |
| `com.mybrain.harness-retro.plist` | launchd schedule (Sunday 18:00). Ship-only — the owner installs manually |
| `.digest.json` | Generated digest (gitignored) — input for the retro analysis |

Reports land in `50-learning/harness-retro/YYYY-WW.md`.

## Run manually

```bash
# Full skill (recommended) — parse + analyze + write report + Slack ping
/harness-retro

# Or just the parser (debug / inspect signals)
bun .claude/skills/harness-retro/parse-transcripts.ts --days 7 --summary
```

## Schedule (launchd — the owner's default)

```bash
sed "s|__HOME__|$HOME|g" .claude/skills/harness-retro/com.mybrain.harness-retro.plist > ~/Library/LaunchAgents/com.mybrain.harness-retro.plist
launchctl load ~/Library/LaunchAgents/com.mybrain.harness-retro.plist
# run once now:
launchctl start com.mybrain.harness-retro
# logs:
tail -f ~/Library/Logs/harness-retro.log
```

To run even when the Mac is off, register via `/schedule` (remote trigger) instead:
```
/schedule add harness-retro "0 18 * * 0" /harness-retro
```

## Notes

- Single-developer (the owner) in v1. CONFIG lives at the top of `parse-transcripts.ts`. Later: parameterize per-developer, then company-wide (9ops). Do not build multi-user infra yet.
- Secrets are scrubbed before anything is written to the vault. False positives (over-redaction) are intentional and acceptable.
