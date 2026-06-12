# Repository-state comparison — the one strategy

## The trap: `git diff <baseline>..HEAD`

A two-dot range compares two **commits**. An autonomous Supergoal run frequently leaves
work **uncommitted** — staged, unstaged, or brand-new untracked files.

## The strategy: complete working-tree state vs baseline

| What | How | Captures |
|------|-----|----------|
| Tracked changes | `git diff <baseline>` (single revision, NO `..HEAD`) | committed, staged, unstaged, deleted |
| Untracked files | `git ls-files --others --exclude-standard` | brand-new deliverables |
| Invalid/unavailable baseline | filesystem existence (`-e`, `git ls-files`) | graceful degradation |

## The implementation: `scripts/repo-state.sh`

```bash
repo-state.sh deliverable   <baseline> <path>   → present|missing
repo-state.sh changed-files <baseline>           → paths changed
repo-state.sh added-lines   <baseline>           → added/new lines
```

### Audit deliverable check
```bash
bash <run-root>/repo-state.sh deliverable "$(baseline)" "<path>"
```

### Per-phase cleanliness check
```bash
bash <run-root>/repo-state.sh added-lines "$(baseline)" > /tmp/sg-added
grep -cE 'console\.log|console\.error' /tmp/sg-added   # JS/TS
grep -cE '\b(TODO|FIXME|XXX)\b'        /tmp/sg-added
```
