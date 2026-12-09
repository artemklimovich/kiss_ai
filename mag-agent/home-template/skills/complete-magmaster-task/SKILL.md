---
name: complete-magmaster-task
description: Завершить задачу MAG Master — complete_task, assigneeId/assigneeAgentId, link_task_to_commit. Обязательно в конце каждой сессии с реализованной работой.
---

# Завершить задачу MAG Master

Используй в **конце сессии**, когда код и коммит по задаче готовы, и сразу после `git commit`, если коммит относится к задаче.

MCP-сервер MAG Master подключён в KISS как `magmaster` (`~/.kiss/mcp.json`). Если его инструментов нет — сообщи пользователю, что задачу в MAG Master закрыть не удалось, и не выдумывай идентификаторы.

## Чеклист (выполни все применимые шаги)

### 1. projectId

Из `magmaster.project.json` или параметров задачи. По умолчанию: `magmaster`.

### 2. complete_task

```
action: complete_task
params: {
  projectId,
  taskId,
  solution: { text: "Кратко: что сделано, файлы, коммиты, ограничения." },
  commitHash: "abc1234"   // опционально, если один главный коммит
}
```

- `solution` **обязателен** — без него в UI пустая история.
- Если работа частичная — не вызывай `complete_task`; обнови `decision` через `update_task`.

### 3. link_task_to_commit

Если коммит есть, а `commitHash` не передан в `complete_task`:

```
action: link_task_to_commit
params: { projectId, taskId, commitHash }
```

Несколько коммитов — линкуй главный, остальные упомяни в `solution.text`.

### 4. assigneeId / assigneeAgentId

```
action: update_task
params: { projectId, taskId, assigneeId: "<user-uuid>" }
// или assigneeAgentId: "<agent-id>"
```

- Сессия с пользователем → `assigneeId` = инициатор (обычно `createdByUserId` задачи).
- Исполнитель — агент → дополнительно `assigneeAgentId` (можно задать оба: владелец-человек + исполнитель-агент).
- Только агент → один `assigneeAgentId`.

### 5. База знаний (опционально)

`update_knowledge_base` — только проверенные факты, без секретов. Правила: `docs/KNOWLEDGE-BASE-RULES.md`.

## Напоминание

Перед кодом: `get_task` → при необходимости `update_task_status` → `in-progress` (навык `work-on-magmaster-task`).

## Антипаттерн

❌ Коммит + push без `complete_task` / `assigneeId` / `link_task_to_commit`
✅ Задача в MAG Master отражает реальное состояние репозитория
