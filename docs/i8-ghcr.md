# I8.2.1 · Приватный выпуск Make Smeta

22.12.2026. Ветка `codex/i8-private-ghcr` создана от проверенного `origin/main` репозитория YaroslavTaranich/make-smata (`e81a23152a2751d2737d3b6f74b8e9dada9ce972`). Итоговый SHA реализации — `0e38f73492d0ee64a8d3d234358d99bce04add4c`. SHA завершающего коммита документации выдаёт `git log -1 --format=%H -- docs/i8-ghcr.md`. Локальные main и codex/i8-release-sync остались на 6ab08f9 с тем же деревом, что e81a231. Сохранены изменения tasks/todo.md и неотслеживаемые tasks/infrastructure.md, .codex-attachments/.

Код готов к согласованию push и draft PR. Публикация заблокирована до проверки имени, защиты ветки, допуска окружения, обновления Infra и нативного CI. Workflow по исходному аудиту отключён. Настройки, пакеты и соседние репозитории не менялись. Удалённых запусков, push, тегов Git, PR и доступа к VPS не было.

## Контракт для основного чата

- Единственный новый репозиторий — `ghcr.io/yaroslavtaranich/make-smeta-manager-private`. Анонимный GHCR pull scope вернул 403, GitHub Packages REST — 401. Доступного подключения с чтением Packages нет. Существование, свободное имя и видимость не установлены. Суффикс private сам по себе ничего не гарантирует. Старый публичный пакет и его слои сохраняются.
- Источник — успешный workflow_dispatch deploy.yml на защищённой main, SHA из head_sha. V = `<40 lowercase hex>-<run_id>-<run_attempt>`. Единственный тег образа — V. OCI version = V, revision = SHA, source = https://github.com/YaroslavTaranich/make-smata. Buildx собирает linux/amd64 дважды из одного коммита. Базовый node:24-alpine может измениться между сборками. Использовать только digest опубликованной сборки.
- Артефакт Actions `make-smeta-V` содержит `make-smeta-V.tar.gz` и `make-smeta-V.tar.gz.sha256`. Корень архива V, внутри production Compose, шаблон env, deploy с обоими Caddyfile, shared overlay, сценариями установки, миграций и backup, database/*.sql и release.json. Проверять доверенный запуск, ID артефакта и SHA-256 до распаковки.
- В release.json сохранены project=make-smeta, version=V, commit=SHA, api=4stage-page-leads-v1, manager=`ghcr.io/yaroslavtaranich/make-smeta-manager-private@sha256:<64 lowercase hex>`, files (путь → SHA-256 без самого манифеста), schema (SHA-256 от Python json.dumps отсортированных пар путь SQL и хеш). В infra/v1 platform и build_domain остаются null. Платформу проверять отдельно.
- В taranich-infra/scripts/release_manifest.py заменить только REPOS[SMETA]["manager"] на make-smeta-manager-private, сохранить точное сравнение владельца и digest. Актуализировать tests/rehearse_i4.py, tests/test_selection.py, tests/test_releases.py, оставить отрицательный тест старого имени. В scripts/select_release.py для Make Smeta требовать workflow_dispatch. Пересчитать суммы для реального запуска и проверить target=local. Локально describe отклонил синтетический комплект со старым списком и принял его при замене этой записи только в памяти.
- Переход I2 описан в [инструкции](../DEPLOYMENT.md#4-установка-и-возврат). Старый digest допускается только по хешу установленного current или при rollback на previous. Сохранять state.json, каталоги, исходный bind mount Caddy и оба образа. После возврата вперёд переходить через deploy нового комплекта. Без доверенного состояния автоматический переход не предусмотрен.

## Перед выпуском

1. Владелец проверяет Packages и доступ репозитория. При публичном или неидентифицированном существующем пакете остановиться. Для нового подтвердить режим создания, после первой записи проверить Private, привязку, отсутствие анонимного pull и чтение по digest отдельной учётной записью. Публикация использует только GITHUB_TOKEN. Секреты VPS не нужны.
2. После согласования включить Verify and package с отсутствующим MAKE_SMETA_PUBLISH. Проверить PR и принятый SHA. Защитить main через PR, обязательные verify и image, запрет удаления и force push. Для ghcr-release разрешить только main, настроить согласованное ручное ревью. Учитывать отсутствие независимого проверяющего по аудиту Infra.
3. Сверить SHA и очередь, задать переменную репозитория MAKE_SMETA_PUBLISH=true на один ручной запуск main с boolean publish=true. По умолчанию false. После попытки снять флаг и проверить очередь. При неудаче загрузки архива один образ выпуском не считать. Не удалять версии для отката после истечения срока артефактов.

## Локальная проверка

- Node 24.22.3, Yarn 1.22.22, yarn verify — Prettier, ESLint, 5 тестов и Next.js build прошли.
- actionlint 1.7.9, bash -n, git diff --check прошли. Полные SHA checkout v4.3.1, setup-node v4.4.0 и upload-artifact v4.6.2 сверены через git ls-remote с тегами исходных репозиториев.
- ruby deploy/test-publication.rb проверил условие из YAML с подставными значениями. Push, PR, другой ref, отсутствие защиты, пропуск условий, false и неуспешные проверки блокируют publish. Проверены environment и права. Оба режима build-manager.sh прогнаны с заглушкой docker и синтетическим digest. Реального входа в GHCR и записи не было.
- bash deploy/test-package.sh — распаковка, обе конфигурации Compose, отказ при подмене владельца, имени, теге, дефекте digest, неверном commit, порче архива и файла, восстановление после ошибки запуска и переход старый → новый → старый с имитацией Docker.
- bash deploy/test-release.sh — изолированный проект i2-d2ceee326eb7 с локальным Manager и синтетическими digest. PostgreSQL 16, Directus 12.3.1, Caddy, переключение current/previous, сохранение двух заявок и ID прокси, отказы при изменении структуры и миграции 012 прошли. Внутренний API 401/200, внешний 404. Тестовые ресурсы удалены. Контракт smeta.4stage.ru, общего Caddy и 4stage не менялся. Реальные DNS, TLS и сквозная отправка не проверялись.
- В deploy/backup прошли test-remote-backup-retention.sh и test-webdav.sh с отклонением повреждённой копии на loopback.
- Контекст CI берётся из Git по SHA и фильтруется по списку разрешённых исходников и конфигурации. В public сейчас только .gitkeep. Новые ресурсы потребуется явно включать. Дампы, локальные env, загрузки, .next и node_modules хоста не копируются. Проверять сами исходники на встроенные секреты перед выпуском.
- Docker Buildx без публикации прошёл все стадии Dockerfile на linux/arm64. На linux/amd64 под QEMU Next.js завершился с SIGSEGV. Диагностические параметры не помогли и в Git не внесены. Целевая сборка требует нативной проверки на amd64 с выключенным флагом.

## Изменённые файлы

- .github/workflows/deploy.yml, deploy/build-manager.sh, manager-app/Dockerfile, manager-app/.dockerignore
- deploy/release.py, deploy/test-package.sh, deploy/test-publication.rb, deploy/test-release.sh
- DEPLOYMENT.md, docs/i2-release.md, docs/i8-ghcr.md
