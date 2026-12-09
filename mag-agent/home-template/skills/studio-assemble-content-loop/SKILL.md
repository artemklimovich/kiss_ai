---
name: studio-assemble-content-loop
description: Контур MAG «Студия → сборка/генерация → артефакт → мастер-пост → календарь» через MCP magmaster. Использовать вместо Jarvis/Postiz для видео, роликов RouterAI и ffmpeg-сборок.
---

# Контент-OS MAG

Мастер-пост не различает картинку, ролик RouterAI и ffmpeg-сборку. Все три пишут `Artifact`, дальше `baseAssetRefs`. Инструменты — у MCP-сервера `magmaster`.

## Люди

1. Студия → вкладка Видео → **Сборка** (по умолчанию **Режиссёр: 3 монтажа**) или Генерация.
2. Результат → **В мастер-пост**.
3. Подготовить ассеты → Готовность → ближайший слот очереди → контент-план.
4. Автопост: Настройки проекта → Функции → «Автопубликация».

## Агенты (MCP)

1. `studio_generate_and_store` / `studio_generate_video_and_store` / `studio_assemble_and_store`
   - assemble по умолчанию ждёт job (`wait:false` — только `{ jobId }`). `recipeId: director_plan` ждёт `awaiting_review` (`waitUntil: review`); затем `jobId` + `candidateId` или изменённый `edl` собирает mp4. `artifactId` берём из ответа.
   - Патч плана: тот же `jobId` + `edl` (подрезать клип, сменить текст overlays).
   - Restyle куска 2–15 с: `jobId` + `restyle: { clipId, startMs, endMs, prompt, recipeId }` — сервер режет клип, вызывает generate-video (биллинг), сохраняет исходное аудио и вклеивает `apply_edl`. `stitch:false` только готовит кусок.
2. `create_master_post` с `baseAssetRefs: [{ artifactId }]`
3. `create_content_variants` + `scheduledAt`
4. `prepare_content_assets` (видео уходит в очередь, не держит HTTP)
5. `validate_content_variants`
6. Публикация только с `confirm:true` / whitelist

## Рецепты сборки

- По умолчанию `recipeId: director_plan`: корзина до 10 → Whisper → 3 MagEdl 1.1 с плашками из бренд-кита → человек выбирает / подрезает → `apply_edl`.
- Быстрый fallback без режиссёра: `make_shorts`.
- Точечные: `cut_silence`, `reframe_9x16`, `concat`, `burn_subtitles`, `clip_range`, `clip_by_transcript`, `export_jianying`. Или `ops[]` + `sourceArtifactIds`.

Restyle не ходит в RouterAI из ffmpeg-воркера: это клей поверх `generate-video` + новый `apply_edl`. GPU-ферму и Magistr в этом контуре не используем.

Экспорт Jianying/CapCut — артефакт `role=editor_project`. В соцсети публикуется MAG-файл, а не проект редактора.

## Осторожность

Генерация видео и restyle тарифицируются. Перед вызовом, который тратит деньги, и перед публикацией в соцсети — подтверждение пользователя.
