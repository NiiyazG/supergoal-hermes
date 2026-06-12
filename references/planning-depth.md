# Planning Depth — the bar to clear

A plan deserves the "Super" prefix when, reading it cold, a competent engineer could:

1. **Predict every file that will be created or touched.**
2. **Name the top 3 things that could go wrong** and what we're doing about each.
3. **Verify each phase independently** without reading the next one.
4. **Tell you what "done" looks like** in measurable terms, not vibes.

## Things to think about, by task type

### Greenfield projects
- Stack choice and **why**
- Initial directory structure
- What's deferred to later and why that's safe

### Brownfield features
- What existing patterns/conventions the new code must match
- Migration story if data model changes
- Backwards compatibility surface

### Bug fixes
- The actual root cause, not just the symptom
- What tests would have caught this (and should now exist)
- Regression surface

### Refactors
- The current pain (concrete, not abstract)
- The destination state
- Intermediate states (each phase should leave codebase buildable)

### UI work
- Reference designs / inspiration
- Existing design tokens — match, don't reinvent
- Accessibility: keyboard, screen reader, focus states, contrast
- Empty / loading / error states (60% of "polish")
