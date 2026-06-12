# Supergoal Hermes Edition

Планируй глубоко, затем выполняй автономно — до полной готовности.

**Supergoal Hermes Edition** — это адаптация оригинального [supergoal](https://github.com/robzilla1738/supergoal) (Robert Courson, MIT) под архитектуру [Hermes Agent](https://github.com/NousResearch/hermes-agent). Навык сканирует кодовую базу, применяет сохранённую память, исследует лучшие практики, декомпозирует задачу на фазы, получает одно подтверждение — и запускает **автономного оркестратора** через `delegate_task`, который проходит все фазы с авто-повтором, fix-spec восстановлением и per-phase записью в память.

## Как это работает

```mermaid
flowchart TD
    Start(["Пользователь: сделай X"]) --> S0["Этап 0: память + инструменты"]
    S0 --> S1["Этап 1: сбор требований"]
    S1 --> S2["Этап 2: разведка кодовой базы"]
    S2 --> S3["Этап 3: глубокий анализ + риски"]
    S3 --> S4["Этап 4: декомпозиция на фазы"]
    S4 --> S5["Этап 5: запись ROADMAP + фаз"]
    S5 --> S6["Этап 6: обзор плана + правки"]
    S6 --> S7["Этап 7: запуск оркестратора"]
    S7 --> LOOP["Оркестратор: фаза 1 → фаза 2 → ... → аудит"]
    LOOP --> DONE(["Готово ✓"])
```

Двое человеческих ворот: **уточняющие вопросы** и **обзор плана**. Всё остальное — автономно.

## Отличия от оригинала

| Оригинал (Claude Code) | Hermes Edition |
|---|---|
| `/goal` — автономная петля с evaluator'ом | `delegate_task` с оркестратором |
| `AskUserQuestion` (инструмент Claude Code) | `clarify` (инструмент Hermes) |
| `Context7` / MCP Claude | `searxng-search` + `web_search` |
| Память Claude (`~/.claude/memory/`) | `memory` tool Hermes |
| Transcript-блоки для evaluator'а | Блоки в результате оркестратора |

## Установка

```bash
# Клонируй репозиторий
git clone https://github.com/NiiyazG/supergoal-hermes /tmp/supergoal-hermes

# Скопируй навык
mkdir -p ~/.hermes/skills/dev/
cp -r /tmp/supergoal-hermes ~/.hermes/skills/dev/supergoal
```

Или одной командой:
```bash
mkdir -p ~/.hermes/skills/dev && \
git clone https://github.com/NiiyazG/supergoal-hermes ~/.hermes/skills/dev/supergoal
```

## Использование

В чате с Hermes Agent:

> Спланируй и реализуй Telegram-бота на Python с базой SQLite  
> Разберись и сделай скрипт для парсинга логов  
> Автономно сделай рефакторинг модуля авторизации  

Агент загрузит навык, пройдёт 7 этапов (контекст → сбор → разведка → анализ → фазы → обзор → оркестратор), и оркестратор сам выполнит цепочку фаз с авто-исправлением ошибок.

## Структура навыка

```
skills/supergoal/
├── SKILL.md                     # Основная инструкция
├── scripts/
│   ├── claim-run.sh             # Атомарный захват per-run директории
│   ├── repo-state.sh            # Сравнение рабочего дерева с baseline
│   ├── detect-env.sh            # Разведка greenfield
│   ├── detect-stack.sh          # Определение стека (brownfield)
│   ├── summarize-repo.sh        # Карта репозитория
│   └── validate-phase.sh        # Валидация структуры фазы
├── templates/
│   ├── ROADMAP.md               # Шаблон плана фаз
│   ├── STATE.md                 # Шаблон прогресс-файла
│   ├── phase-goal.txt           # Шаблон спецификации фазы
│   └── PROTOCOL.md              # Протокол выполнения (для оркестратора)
└── references/
    ├── planning-depth.md        # Критерии глубины плана
    ├── phase-design.md          # Как нарезать фазы
    ├── goal-format.md           # Формат /goal (для справки)
    └── repo-state-comparison.md # Стратегия сравнения с baseline
```

## Требования

- **Hermes Agent** от Nous Research
- Bash, Git (для скриптов разведки и аудита)
- Опционально: SearXNG на `localhost:8080` (для web-поиска best practices)

## Лицензия

MIT — как и оригинальный [supergoal](https://github.com/robzilla1738/supergoal).

## Благодарности

Оригинальный навык [supergoal](https://github.com/robzilla1738/supergoal) создан **Robert Courson** ([@robzilla1738](https://github.com/robzilla1738)). Эта версия — адаптация под Hermes Agent с заменой Claude Code/Codex-специфичных механизмов на Hermes-эквиваленты.

---

Made for [Hermes Agent](https://github.com/NousResearch/hermes-agent) by Nous Research.
