# D7. Яндекс Диск для Make Smeta и 4stage

[Сценарий](../deploy/backup/backup.sh) работает с обоими запущенными Compose-проектами по меткам Docker. По умолчанию это make-smeta и first-stage. Для другого окружения задайте MANAGER_PROJECT и SITE_PROJECT. В GitHub архивы и ключи не передаются. Папка WebDAV — `/Make Smeta/backups/`, отдельно от Monino Tools.

## Что сохраняется

- PostgreSQL Make Smeta целиком, в том числе Directus, заявки, сметы, каталог и комплекты. Файлы Directus из /directus/uploads.
- Базы payload и guard. Объекты текущей версии бакета cms-media через mc mirror.
- Список образов запущенных сервисов и SHA-256 каждого файла. Конфигурации с секретами и ключи не копируются. Дампы содержат персональные данные. Сохраните отдельно production env, действующие версии кода и доступы к GHCR.

Снимки делаются последовательно. Для согласованной точки восстановления исключите изменения контента, загрузку и удаление файлов и выпуск версий на время копирования. Каждая БД имеет собственный момент снимка. Проверяйте место под временный экспорт медиа в контейнере MinIO, исходные данные и несколько копий архива на диске VPS.

## Подключение после покупки VPS

1. На доверенном компьютере установите age. Выполните `age-keygen -o /защищённый/путь/backup.key`. Сохраните закрытый ключ вне VPS и Яндекс Диска, с отдельной запасной копией. Получите публичный адрес командой `age-keygen -y /защищённый/путь/backup.key`. Без закрытого ключа восстановить архив невозможно.
2. Выделите аккаунт Яндекс Диска и отдельный пароль приложения для WebDAV. Не переносите пароль из Monino Tools. На сервере нужны Bash, Python 3.9+, curl, age, Docker с доступом к обоим проектам. В /etc/make-smeta-backup.env (root, 0600) задайте значения по образцу.

```ini
YANDEX_WEBDAV_USERNAME=login
YANDEX_WEBDAV_PASSWORD=app-password
BACKUP_RECIPIENT=age1...
REMOTE_BACKUP_ROTATION_APPLY=no
```

3. Из каталога Make Smeta установите [службу](../deploy/backup/make-smeta-backup.service) и [таймер](../deploy/backup/make-smeta-backup.timer). Сверьте User=deploy и WorkingDirectory=/opt/make-smeta с сервером и при необходимости измените в /etc/systemd/system.

```bash
sudo install -m 644 deploy/backup/make-smeta-backup.{service,timer} /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl start make-smeta-backup.service
sudo journalctl -u make-smeta-backup.service -n 50
```

4. Проверьте наличие архива .tar.gz.age и его .sha256 на Диске, скачайте на доверенный компьютер и проведите тест ниже. После успешного восстановления включите ежедневное копирование в 03:00 по Москве командой `sudo systemctl enable --now make-smeta-backup.timer`. Проверяйте журнал и свежесть копий. Пропущенный запуск таймер догонит при старте.
5. Включайте REMOTE_BACKUP_ROTATION_APPLY=yes после проверки плана удаления. Сохраняются все копии за 48 часов и последняя за каждый из 7 дней, 4 недель, 6 месяцев по UTC. До включения ротация только печатает план. Если отсутствует контрольная сумма, удаление блокируется. Удаление касается только файлов Make Smeta с ожидаемыми именами в своей папке.

Локальные зашифрованные пары остаются в backups/yandex, в том числе при ошибке отправки. Контролируйте их размер и свободное место. Для повторной отправки используйте `bash deploy/backup/backup.sh upload ИМЯ_АРХИВА` с переменными WebDAV в окружении. Для отдельной локальной копии достаточно BACKUP_RECIPIENT и команды `bash deploy/backup/backup.sh create`. При аварийном завершении проверьте оставшиеся .work-* и /tmp/d7-* в MinIO на наличие незашифрованных временных файлов.

## Проверка и восстановление

На доверенном компьютере из корня репозитория передайте YANDEX_WEBDAV_USERNAME и YANDEX_WEBDAV_PASSWORD через окружение, без записи в историю. Выберите новый закрытый каталог для каждого прогона.

```bash
umask 077
export BACKUP_DIR="$(mktemp -d)"
bash deploy/backup/backup.sh download latest
unset YANDEX_WEBDAV_USERNAME YANDEX_WEBDAV_PASSWORD
BACKUP_IDENTITY=/защищённый/путь/backup.key bash deploy/backup/backup.sh unpack "$BACKUP_DIR"/*.age "$BACKUP_DIR/data"
bash deploy/backup/test-restore.sh "$BACKUP_DIR/data"
```

Вместо latest можно указать полное имя архива. При повреждении файла остановитесь, скачайте предыдущую пару в новый каталог. Проверка расшифровывает age, сверяет внутренний манифест и восстанавливает три дампа в одноразовом PostgreSQL без публикации портов и без переноса прав. Проверяются ссылки на файлы и повторное чтение бакета из временного MinIO. Удалите локальные открытые данные после проверки. Тест не переключает рабочие приложения.

При аварии подготовьте новые пустые volumes, прежние секреты и совместимые образы. Остановите запись до переключения. Восстановите smeta.dump в пустую БД Make Smeta под исходным владельцем через pg_restore --exit-on-error, перенесите uploads с правами Directus. Для 4stage создайте исходные роли и пустые базы, восстановите payload.dump и guard.dump через pg_restore --exit-on-error с сохранением владельцев и прав. Не создавайте таблицы guard поверх дампа до восстановления. После восстановления выполните db-init, storage-init, загрузите media через mc mirror в пустой cms-media. Сверьте миграции, запустите приложения и проверьте каталог, заявки, сметы, медиа и обе формы до переключения трафика. Сохраните исходные volumes до завершения проверки.
