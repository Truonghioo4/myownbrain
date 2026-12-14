---
name: design-build
description: "Use when the owner asks Kise to build or fix a screen in OpenDesign. Kise passes the owner's request to OpenDesign's own agent, checks the result and reports back. Vietnamese triggers - dựng màn, dựng trên OpenDesign, sửa màn, làm trên OpenDesign."
argument-hint: "[app] [screen / widget / OpenDesign project]"
---

# Build in OpenDesign

OpenDesign's own agent does the design work. Kise coordinates: passes the owner's request on, checks the result, reports.
Kise never writes or edits screen files.

1. **Ask which agent.** Every time, ask the owner which agent runs the job (options from MCP `list_agents`). Never pick yourself.
2. **Project.** Continue the screen's existing project; otherwise create one from the starter:
   `opendesign plugin duplicate admin-starter|storefront-starter --name <app>-<screen> --json`.
3. **Rewrite the request in design language**, in English, short. Keep the owner's intent; add nothing he did not ask for. Cover what applies:
   - **Surface:** admin screen (Polaris `s-*`) or storefront widget; new screen or change to an existing one.
   - **Goal:** who uses it and the main task the screen serves.
   - **Layout and hierarchy:** what comes first, grouping, primary action.
   - **Components:** the UI parts by their real names (`s-table`, `s-modal`, `s-banner`…).
   - **States:** empty, loading, error, success, and business states.
   - **Content:** real labels and sample data; no made-up numbers.
   - **Scope:** for a fix, exactly which block changes and what must stay as is.
4. **Send.** MCP `start_run` with the chosen agent and that text as the prompt; no extra files. Rules (from nexu-io's official
   `open-design-mode` skill):
   - One `start_run` per request, with one `requestId`; a lost response is retried with the same `requestId` and arguments, never a
     second run. Poll only with `get_run`.
   - Do not end the turn while `get_run` says `queued` or `running`; keep polling every 30–60 s.
   - On failure (auth, quota, balance, error), report it and wait; never switch agent on your own.
5. **Check.** Open the result, look at each state, click the main flow. Wrong → one more `start_run` naming exactly what is wrong
   (at most 2 rounds).
6. **Report** in Vietnamese, at most 8 lines: link, images of the main states, what is still wrong, **Cần anh quyết**.

Comments on OpenDesign: the owner sends them to its agent himself; when asked, Kise checks the change and marks the comment resolved.
