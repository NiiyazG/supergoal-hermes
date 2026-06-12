# Goal format reference (original Claude Code/Codex — for reference)

## What /goal actually is

`/goal <end-state condition>` is a host slash command in Claude Code and Codex.
It is **not** a task description — it's a **measurable end-state condition**.
A fast evaluator checks the condition against the transcript after each agent turn.

## Supergoal's Hermes adaptation

Hermes Agent does NOT have `/goal`. Instead, the Hermes Edition uses **delegate_task**
with an orchestrator role. The orchestrator reads PROTOCOL.md and runs the phase loop
internally — just like a `/goal` session would, but within a single sub-agent call.

## Required transcript blocks (used by both original and Hermes edition)

- `SUPERGOAL_PHASE_START` — once per phase, at execution start
- `SUPERGOAL_PHASE_VERIFY` — once per phase, before DONE (includes cleanliness)
- `SUPERGOAL_PHASE_DONE` — once per phase, final block
- `MEMORY_SAVED` — once per phase, between VERIFY and DONE
- `AUDIT_START` / `AUDIT_VERIFY` / `AUDIT_GAPS` / `AUDIT_COMPLETE` / `AUDIT_HANDOFF`
- `SUPERGOAL_RUN_COMPLETE` — after AUDIT_COMPLETE
- `FAILURE_PROBE` / `FAILURE_ESCALATE` / `FAILURE_HANDOFF`
