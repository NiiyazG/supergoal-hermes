#!/usr/bin/env bash
# summarize-repo.sh — сжатая карта репозитория для контекста планирования
# Выводит markdown в stdout.

set -uo pipefail

echo "# Repo map"
echo
echo "_Generated $(date '+%Y-%m-%d %H:%M:%S')_"
echo

echo "## Top-level layout"
ls -A1 2>/dev/null | grep -v "^\." | head -40 | sed 's/^/- /'
echo

echo "## File counts (top extensions)"
if [[ -d .git ]]; then
  git ls-files 2>/dev/null | awk -F. 'NF>1 {ext=$NF; if(length(ext)<=6) c[ext]++} END {for(e in c) print c[e], e}' | sort -rn | head -10 | awk '{print "- `."$2"`: "$1" files"}'
else
  find . -type f \( -not -path './node_modules/*' -not -path './.git/*' -not -path './dist/*' -not -path './build/*' \) 2>/dev/null | awk -F. 'NF>1 {ext=$NF; if(length(ext)<=6) c[ext]++} END {for(e in c) print c[e], e}' | sort -rn | head -10 | awk '{print "- `."$2"`: "$1" files"}'
fi
echo

echo "## Largest source files (top 15 by line count)"
if [[ -d .git ]]; then
  git ls-files 2>/dev/null | grep -Ev '\.(json|lock|yaml|yml|md|svg|png|jpg|jpeg|gif|webp|woff2?|ttf|otf|map|min\.js|min\.css)$' | while read -r f; do
    [[ -f "$f" ]] && wc -l "$f" 2>/dev/null
  done | sort -rn | head -15 | awk '{print "- `"$2"` ("$1" lines)"}'
fi
echo

echo "## Recent activity (last 10 commits)"
if [[ -d .git ]]; then
  git log --no-merges --pretty=format:"- \`%h\` %ad %s" --date=short -10 2>/dev/null
  echo
fi
echo

echo "_End repo map._"
