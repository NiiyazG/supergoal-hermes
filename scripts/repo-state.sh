#!/usr/bin/env bash
# repo-state.sh — оценка ПОЛНОГО состояния рабочего дерева относительно baseline коммита.
#
# Стратегия (полное состояние vs baseline):
#   tracked changes (закоммиченные + staged + unstaged + удалённые)
#       = git diff <baseline>   (одиночная ревизия, НЕ <baseline>..HEAD)
#   untracked deliverables (новые файлы без git add)
#       = git ls-files --others --exclude-standard
#   невалидный / недоступный baseline
#       → деградирует до проверки существования на файловой системе.
#
# Использование:
#   repo-state.sh deliverable   <baseline> <path>
#       → "present — <evidence>" (exit 0) | "missing" (exit 1)
#   repo-state.sh changed-files <baseline>
#       → список изменённых путей с baseline
#   repo-state.sh added-lines   <baseline>
#       → все добавленные/новые строки с baseline

set -uo pipefail

in_git_repo() { git rev-parse --is-inside-work-tree >/dev/null 2>&1; }

baseline_ok() {
  local b="${1:-}"
  [ -n "$b" ] || return 1
  [ "$b" = "no-git" ] && return 1
  git rev-parse --verify --quiet "${b}^{commit}" >/dev/null 2>&1
}

cmd_deliverable() {
  local baseline="$1" path="$2"

  if in_git_repo && baseline_ok "$baseline"; then
    local stat
    stat="$(git diff --stat "$baseline" -- "$path" 2>/dev/null || true)"
    if [ -n "$stat" ]; then
      printf 'present — changed vs baseline (%s)\n' \
        "$(printf '%s' "$stat" | tail -1 | sed 's/^[[:space:]]*//')"
      return 0
    fi
    local untracked
    untracked="$(git ls-files --others --exclude-standard -- "$path" 2>/dev/null | head -1 || true)"
    if [ -n "$untracked" ]; then
      printf 'present — untracked new file (%s)\n' "$untracked"
      return 0
    fi
    if [ -e "$path" ] || [ -n "$(git ls-files -- "$path" 2>/dev/null | head -1 || true)" ]; then
      printf 'present — exists, unchanged since baseline\n'
      return 0
    fi
    printf 'missing\n'
    return 1
  fi

  if [ -e "$path" ]; then
    printf 'present — exists on disk (baseline unavailable)\n'
    return 0
  fi
  if in_git_repo && [ -n "$(git ls-files -- "$path" 2>/dev/null | head -1 || true)" ]; then
    printf 'present — tracked (baseline unavailable)\n'
    return 0
  fi
  printf 'missing\n'
  return 1
}

cmd_changed_files() {
  local baseline="$1"
  if in_git_repo && baseline_ok "$baseline"; then
    {
      git diff --name-only "$baseline" 2>/dev/null || true
      git ls-files --others --exclude-standard 2>/dev/null || true
    } | LC_ALL=C sort -u | sed '/^$/d'
  fi
  return 0
}

cmd_added_lines() {
  local baseline="$1"
  if in_git_repo && baseline_ok "$baseline"; then
    git diff "$baseline" 2>/dev/null | grep '^+' | grep -v '^+++' | sed 's/^+//' || true
    git ls-files --others --exclude-standard -z 2>/dev/null | while IFS= read -r -d '' f; do
      [ -f "$f" ] && LC_ALL=C grep -Iq . "$f" 2>/dev/null && cat -- "$f"
    done
  fi
  return 0
}

sub="${1:-}"
shift 2>/dev/null || true
case "$sub" in
  deliverable)
    [ "$#" -ge 2 ] || { echo "usage: repo-state.sh deliverable <baseline> <path>" >&2; exit 2; }
    cmd_deliverable "$1" "$2"
    ;;
  changed-files)
    [ "$#" -ge 1 ] || { echo "usage: repo-state.sh changed-files <baseline>" >&2; exit 2; }
    cmd_changed_files "$1"
    ;;
  added-lines)
    [ "$#" -ge 1 ] || { echo "usage: repo-state.sh added-lines <baseline>" >&2; exit 2; }
    cmd_added_lines "$1"
    ;;
  ""|-h|--help|help)
    cat >&2 <<'EOF'
repo-state.sh — evaluate the complete working-tree state vs a baseline commit.

  repo-state.sh deliverable   <baseline> <path>   present|missing (+ evidence), exit 0|1
  repo-state.sh changed-files <baseline>          paths changed since baseline
  repo-state.sh added-lines   <baseline>          added/new lines since baseline
EOF
    exit 2
    ;;
  *)
    echo "repo-state.sh: unknown subcommand '$sub' (try deliverable|changed-files|added-lines)" >&2
    exit 2
    ;;
esac
