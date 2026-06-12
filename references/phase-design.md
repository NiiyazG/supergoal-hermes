# Phase Design — slicing work that auto-chains cleanly

## How many phases?

**Whatever the task actually needs.** Phase count is derived, not chosen.

Two tests for whether you have the right count:

1. **Each phase is independently verifiable.** It builds, typechecks, lints, and tests on its own.
2. **Each phase delivers one coherent thing.** If you can't write its name in five words without using "and", split.

## Phase shapes that work

### Standard 5-phase shape (feature work)
1. **Foundation** — types, schemas, migrations, scaffolding.
2. **Core mechanic** — the central thing the feature does.
3. **Integration** — wire into existing surfaces.
4. **States & edges** — loading, empty, error, unauthorized, offline.
5. **Polish & Harden** — copy, a11y, perf, security review, regression sweep.

### Brownfield refactor shape
1. **Safety net** — characterization tests.
2. **Extract** — pull out abstractions without changing behavior.
3. **Migrate** — move callers to new shape.
4. **Delete** — remove old code.
5. **Polish & Harden** — final sweep.

## Acceptance criteria

- **Observable in the transcript**
- **Atomic** — one fact per criterion
- **Falsifiable** — yes or no, not "kind of"
- **Tied to commands or evidence**

## Cleanliness (grep-checked at VERIFY)

Every phase's VERIFY block reports grep-based counts against added/new lines since baseline:
- Debug prints added (console.log / print / etc.)
- Session TODO/FIXME added
- Dead imports added

Non-zero counts trigger 3-strike unless phase spec declares `Cleanliness override:`.

## The Polish & Harden phase — non-negotiable

Always the last phase. Required sub-passes:
1. UX & copy
2. States (empty, loading, error, unauthorized)
3. Edges (empty inputs, long inputs, special chars)
4. Security (input validation, auth checks, no secrets)
5. A11y (keyboard, focus, screen reader, contrast)
6. Perf (no N+1, no megabyte bundles)
7. Diff review
8. Regression sweep
