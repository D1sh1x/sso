## SSO

Минимальный сервис авторизации (gRPC + SQLite) с миграциями.

### Требования
- Go 1.21+
- SQLite 3 (библиотека ставится автоматически)

### Быстрый старт
1. Установить зависимости:
   ```bash
   go mod tidy
   ```
2. Применить миграции:
   ```bash
   make runmigrate
   ```
   По умолчанию используется база `./storage/sso.db` и миграции из каталога `./migrations`.
3. Запустить сервис:
   ```bash
   make run
   ```

### Конфигурация
Конфиг читается из YAML-файла, путь к которому передаётся флагом `--config` или переменной окружения `CONFIG_PATH`.

Пример: `config/local.yaml`
```yaml
env: "local"      # dev, prod
storage_path: "./storage/sso.db"
token_ttl: 1h
grpc:
  port: 44044
  timeout: 10h
```

Параметры:
- `env` — среда выполнения (`local`, `dev`, `prod`)
- `storage_path` — путь к файлу SQLite
- `token_ttl` — время жизни токена
- `grpc.port` — порт gRPC-сервера
- `grpc.timeout` — таймаут обработки запроса

### Команды Makefile
- `make run` — запуск основного сервиса: `go run cmd/sso/main.go --config=./config/local.yaml`
- `make runmigrate` — запуск мигратора: `go run cmd/migrator/main.go --storage-path=./storage/sso.db --migrations-path=./migrations`

### Миграции
Используется `golang-migrate` (через встроенный раннер в `cmd/migrator`).

Флаги мигратора:
- `--storage-path` — путь к SQLite-файлу
- `--migrations-path` — путь к каталогу миграций
- `--migrations-table` — название таблицы учёта миграций (по умолчанию `migrations`)

Пример запуска вручную:
```bash
go run cmd/migrator/main.go \
  --storage-path=./storage/sso.db \
  --migrations-path=./migrations \
  --migrations-table=migrations
```

### Запуск без Makefile (Windows PowerShell)
```powershell
go run cmd\migrator\main.go --storage-path=./storage/sso.db --migrations-path=./migrations
go run cmd\sso\main.go --config=./config/local.yaml
```

### Архитектура (кратко)
- `cmd/sso` — точка входа сервиса (gRPC-сервер)
- `cmd/migrator` — утилита для применения миграций
- `internal/config` — загрузка и парсинг конфигурации
- `internal/app/grpc` — обёртка gRPC-сервера (запуск/остановка)
- `internal/grpc/auth` — gRPC-обработчики авторизации
- `internal/storage/sqlite` — слой хранения (SQLite)
- `migrations` — SQL-миграции

### Логи
Формат логов зависит от `env`:
- `local` — текстовый формат, уровень `debug`
- `dev` — JSON, уровень `debug`
- `prod` — JSON, уровень `info`

### Полезное
- Переменная окружения `CONFIG_PATH` может заменить флаг `--config`.
- Корректно обрабатываются сигналы `SIGTERM`/`SIGINT` (graceful shutdown).


