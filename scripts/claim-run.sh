#!/usr/bin/env bash
# claim-run.sh — атомарно захватывает уникальную per-run директорию артефактов в .supergoal/.
#
# Использование:
#   claim-run.sh "<описание задачи>"   → выводит путь захваченной run-root директории,
#                                        например .supergoal/add-dark-mode-Ab3Kx9
#
# Только путь выводится, поэтому вызывающие могут захватить его напрямую:
#   SUPERGOAL_ROOT="$(bash claim-run.sh "$ARGUMENTS")"
#
# Уважает $SUPERGOAL_BASE (по умолчанию ".supergoal") как родительскую директорию.

set -u

base="${SUPERGOAL_BASE:-.supergoal}"

slug="$(printf '%s' "${1:-}" \
  | tr '[:upper:]' '[:lower:]' \
  | tr -c 'a-z0-9' '-' \
  | sed -E 's/-+/-/g; s/^-//; s/-$//' \
  | cut -c1-40 \
  | sed -E 's/-$//')"
[ -n "$slug" ] || slug="run"

mkdir -p "$base" || { echo "claim-run.sh: cannot create base dir '$base'" >&2; exit 1; }

runroot="$(mktemp -d "$base/${slug}-XXXXXX" 2>/dev/null)" || {
  echo "claim-run.sh: mktemp failed to claim a run dir under '$base'" >&2; exit 1; }

printf '%s\n' "$runroot"
