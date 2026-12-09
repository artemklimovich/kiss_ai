---
name: magmaster-dev
description: Карта репозитория MAG Master (magmaster) — стек, порты, команды запуска, тестов и guard-проверок, где лежат правила конвенций. Используй перед любой правкой или запуском в C:\Users\artem\MAG-dartalab.ru\magmaster.
---

# Работа в репозитории magmaster

MAG Master — приватный сервис управления задачами, спринтами и базой знаний (прод: magaicrm.ru, приложение app.magaicrm.ru).

## Стек

- API: Node.js + Fastify, Prisma, JWT. Корневой `server.js`, код в `src/`.
- Приложение: React + Vite в `frontend/`. Маркетинг: Next.js в `marketing/`.
- БД: PostgreSQL (docker `magmaster-postgres`, порт 5433, образ pgvector/pgvector:pg16). При недоступности — fallback на JSON.
- MCP-серверы для агентов: `mcp-server.cjs`, `mcp-business.cjs`, `mcp-external.cjs`, пакет `packages/magmaster-mcp`.

## Порты (docs/LOCAL-DEV-PORTS.md)

| Порт | Что | Запуск |
|------|-----|--------|
| 7001 | API `/api/*`, авторизация, БД, админка | `npm start` или `npm run dev` |
| 5173 | Приложение React (Vite, proxy `/api` → 7001) | `npm run frontend:dev` |
| 3001 | Маркетинг Next.js | `npm run dev` из корня или из `marketing/` |

## Команды

- Зависимости уже стоят (`node_modules` в корне). Node 24.20.
- Тесты: `npm run test:unit:<тема>` (`db-first`, `payments`, `smm`, `smart-task`, `knowledge-context`, `trend-watching`), `npm run test:integration`, `npm run test:smoke`, e2e в `tests/e2e`.
- Guard-проверки перед коммитом (то же, что гонит CI в `.github/workflows/ci.yml`):
  `npm run verify:mcp-thin-actions`, `npm run verify:ai-function-bindings`, `npm run verify:load-project-config-guard`, `npm run verify:file-sizes`, сборки `frontend` и `marketing`.
- Секреты только через `.env` / vault; в коде и в `integrations[].settings` их не хардкодить.

## Правила проекта

- `.cursor/rules/codebase-conventions.mdc` — конвенции ядра (`src/`, `magmaster-ui/`, корневые `.js`).
- `.cursor/rules/connector-sdk.mdc` — новый коннектор только через Connector SDK (`src/services/connectors/manifest.js`), чеклист в `docs/CONNECTOR-SDK.md`.
- `.cursor/rules/magmaster-session-close.mdc` — как закрывать задачу и связывать её с коммитом.
- Задачи, спринты и база знаний ведутся в самой MAG Master через её MCP или API; идентификатор проекта — в `magmaster.project.json` (`projectId: magmaster`, `companyId: company-1771359992252`). MCP в KISS подключён как сервер `magmaster`. Проект нельзя создавать без компании.
- Порядок работы по задаче: навык `work-on-magmaster-task` (взять в работу) → код → навык `complete-magmaster-task` (закрыть, назначить, связать с коммитом).
- База знаний проекта: `projects/<projectId>/knowledge-base.md`, правила в `docs/KNOWLEDGE-BASE-RULES.md`.

## Где искать ответы

- `docs/` — более сотни файлов: `ARCHITECTURE.md`, `LOCAL-SETUP-GUIDE.md`, `DEPLOY-CHECKLIST.md`, `RUNBOOKS-STORAGE.md`, руководства по биллингу, MCP, автопубликации.
- `README.md` в корне — краткое описание и стек.
- `INSTALL-AND-RUN.txt` — устаревшее описание (ещё упоминает порт 8080), сверяй с `docs/LOCAL-DEV-PORTS.md`.
