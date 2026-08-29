# NestCP Web Host — яйцо + Docker-образ

Залейте **содержимое этой папки `egg/`** в GitHub-репозиторий (корень репо = Dockerfile, skel/, egg JSON).

При старте сервера Pterodactyl:

1. GitHub Actions собирает образ `ghcr.io/<ваш-логин>/nestcp-webhost:latest`
2. Installer яйца скачивает `skel/` из того же репозитория
3. Контейнер запускает `start.sh`

## 1. GitHub

1. Создайте репозиторий, например `nestcp-webhost` (**Public**, иначе нужен `GIT_TOKEN`).
2. Загрузите файлы из `egg/` в корень.
3. Settings → Actions → General → Workflow permissions → **Read and write**.
4. Settings → Packages → убедитесь, что пакет `nestcp-webhost` после первой сборки **Public** (Package settings → Change visibility).
5. Дождитесь зелёного workflow **Build NestCP image**.

Образ: `ghcr.io/pazitiv4ik/nestcp-webhost:latest`

## 2. Яйцо

Откройте `egg-nestcp-webhost.json` и замените `OWNER` на GitHub-логин:

- `docker_images` → `ghcr.io/OWNER/nestcp-webhost:latest`
- переменная `GIT_REPO` → `https://github.com/OWNER/nestcp-webhost`

Pterodactyl → Nests → Import egg.

## 3. Сервер

Создайте сервер с этим яйцом. Переменные:

| Переменная   | Пример                                      |
|-------------|---------------------------------------------|
| `GIT_REPO`  | `https://github.com/OWNER/nestcp-webhost`   |
| `GIT_BRANCH`| `main`                                      |
| `GIT_TOKEN` | только для private-репо                     |
| `AUTO_UPDATE` | `0` или `1` — тянуть скрипты при каждом старте |

`www/` и `sites.json` GitHub не затирает.

## Обновление

Пуш в GitHub → новый образ. Reinstall сервера (или `AUTO_UPDATE=1` + Restart) подтянет `start.sh` / nginx.

Локальная сборка на ноде больше не нужна, если GHCR-пакет публичный и Wings может его pull.
