#!/usr/bin/env bash
# detect-stack.sh — определение языка, пакетного менеджера, фреймворка, команд сборки/тестов/линта
# Выводит компактное markdown-резюме в stdout.

set -uo pipefail

echo "# Stack context"
echo
echo "_Generated $(date '+%Y-%m-%d %H:%M:%S')_"
echo

echo "## Language signals"

if [[ -f package.json ]]; then
  echo "- **Node/JS/TS** — package.json present"
  if command -v jq >/dev/null 2>&1; then
    name=$(jq -r '.name // "(unnamed)"' package.json)
    version=$(jq -r '.version // "?"' package.json)
    echo "  - Name: \`$name\`, version: \`$version\`"
    deps=$(jq -r '(.dependencies // {}) + (.devDependencies // {}) | keys[]' package.json 2>/dev/null | head -40)
    if [[ -n "$deps" ]]; then
      echo "  - Top dependencies: $(echo "$deps" | head -15 | tr '\n' ',' | sed 's/,$//' | sed 's/,/, /g')"
    fi
    for fw in next react vue svelte solid astro nuxt remix express fastify nestjs hono; do
      if echo "$deps" | grep -qx "$fw"; then
        echo "  - Framework: **$fw**"
      fi
    done
  fi
fi

if [[ -f pyproject.toml || -f requirements.txt || -f setup.py ]]; then
  echo "- **Python** — pyproject.toml / requirements.txt / setup.py present"
fi

if [[ -f Cargo.toml ]]; then
  echo "- **Rust** — Cargo.toml present"
fi

if [[ -f go.mod ]]; then
  echo "- **Go** — go.mod present ($(head -1 go.mod | awk '{print $2}'))"
fi

echo

echo "## Package manager"
if [[ -f pnpm-lock.yaml ]]; then echo "- **pnpm** (pnpm-lock.yaml)"
elif [[ -f yarn.lock ]]; then echo "- **yarn** (yarn.lock)"
elif [[ -f bun.lockb || -f bun.lock ]]; then echo "- **bun** (bun.lock)"
elif [[ -f package-lock.json ]]; then echo "- **npm** (package-lock.json)"
elif [[ -f uv.lock ]]; then echo "- **uv** (uv.lock)"
elif [[ -f poetry.lock ]]; then echo "- **poetry** (poetry.lock)"
elif [[ -f Pipfile.lock ]]; then echo "- **pipenv** (Pipfile.lock)"
elif [[ -f Cargo.lock ]]; then echo "- **cargo** (Cargo.lock)"
elif [[ -f go.sum ]]; then echo "- **go modules** (go.sum)"
else echo "- _none detected_"
fi
echo

echo "## Git"
if [[ -d .git ]]; then
  branch=$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo "?")
  remote=$(git config --get remote.origin.url 2>/dev/null || echo "(no remote)")
  echo "- Branch: \`$branch\`"
  echo "- Remote: $remote"
else
  echo "- Not a git repo"
fi
echo

echo "_End stack context._"
