# Supergoal execution protocol (Hermes Edition)

This file is read by the orchestrator agent at the start of the delegate_task session and followed throughout.

All paths below are rooted at this run's artifact directory (`{{RUN_ROOT}}`).

## The loop

Repeat until `SUPERGOAL_RUN_COMPLETE` is printed:

1. Read `{{RUN_ROOT}}/STATE.md`. Find `Current phase: N`.
2. Read `{{RUN_ROOT}}/phases/phase-N.md`. This is your full work spec.
3. Print `SUPERGOAL_PHASE_START` with the spec's metadata.
4. Do the work described in the spec. Run mandatory commands. Surface evidence.
5. Print `SUPERGOAL_PHASE_VERIFY`: each acceptance criterion `pass|fail` with evidence; engineering checks; **cleanliness checks** — run `bash {{RUN_ROOT}}/repo-state.sh added-lines <Baseline ref>` and grep for debug patterns.
6. **Memory writeback.** Save non-obvious learnings via `memory` tool. Print `MEMORY_SAVED: <name>` or `MEMORY_SAVED: none`.
7. Print `SUPERGOAL_PHASE_DONE`. Update `STATE.md`: mark phase N completed; set `Current phase: N+1`.
8. If N < total phases: continue with phase N+1.
9. If N == total: run the **Final audit** below. Only after `AUDIT_COMPLETE`, print `SUPERGOAL_RUN_COMPLETE`.

## Final audit (Stage 10)

### Audit steps (one round)

1. Print `AUDIT_START` (round number, total phase count, criteria count, mandatory commands).
2. Re-read `{{RUN_ROOT}}/ROADMAP.md`.
3. **Phase completeness:** scan transcript for one `SUPERGOAL_PHASE_DONE` per phase.
4. **Re-run aggregated mandatory commands** once each. Non-zero exit = an `AUDIT_GAP`.
5. **Spot-check verifiable acceptance criteria** across all phases.
5b. **Deliverable check** — for each bullet in ROADMAP.md, run `bash {{RUN_ROOT}}/repo-state.sh deliverable <baseline-ref> "<path>"`. `missing` → `AUDIT_GAP`.
6. Print `AUDIT_VERIFY`.

### If gaps found

1. Print `AUDIT_GAPS`.
2. Write `{{RUN_ROOT}}/phases/audit-fix-<round>.md`.
3. Execute fix spec inline. Up to 3 audit rounds.
4. On 3rd round's failure: `AUDIT_HANDOFF`, stop.

### If zero gaps

1. Print `AUDIT_COMPLETE`.
2. Print `SUPERGOAL_RUN_COMPLETE`.

## Failure recovery (3-strike)

### First failure
1. Print `FAILURE_PROBE` (phase, failed criterion, what was tried, hypothesis).
2. Auto-retry the same phase once.

### Second failure
1. Print `FAILURE_ESCALATE`.
2. Write fix spec at `{{RUN_ROOT}}/phases/phase-N.fix.md`.
3. Execute fix spec inline. On success, advance.

### Third failure
1. Print `FAILURE_HANDOFF` with full probe history.
2. Update `STATE.md`: `Status: BLOCKED`. Stop.

## Memory writeback rules

- Save anything non-obvious a future run would benefit from.
- Use `memory` tool with action='add'.
- Final phase always saves a `project_<slug>` memory.
- Never save secrets, transient task details, or ephemeral state.
