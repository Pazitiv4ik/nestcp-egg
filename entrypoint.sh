#!/bin/bash
# Pterodactyl image entrypoint. Root filesystem is read-only; only /home/container is writable.
set -euo pipefail

cd /home/container || exit 1

export TZ="${TZ:-UTC}"
export HOME="/home/container"
export SERVER_PORT="${SERVER_PORT:-8080}"
export PHP_VERSION="${PHP_VERSION:-8.3}"
export PATH="/usr/local/bin:/usr/bin:${PATH}"

mkdir -p www/default/public_html nginx/conf.d php-fpm logs run tmp/jobs tmp/client_body tmp/proxy tmp/fastcgi tmp/uwsgi tmp/scgi bin ssl .composer .npm

fetch_ok=0
if [ -n "${GIT_REPO:-}" ] && [ -x /opt/nestcp/fetch.sh ]; then
    if [ ! -f /home/container/start.sh ] || [ "${AUTO_UPDATE:-0}" = "1" ]; then
        echo "Installing NestCP files from GitHub..."
        if bash /opt/nestcp/fetch.sh /home/container; then
            fetch_ok=1
        else
            echo "GitHub fetch failed."
        fi
    fi
fi

if [ ! -f /home/container/start.sh ]; then
    echo "Seeding NestCP web stack from Docker image..."
    cp -a /opt/nestcp/skel/. /home/container/
    fetch_ok=1
fi

chmod +x /home/container/start.sh 2>/dev/null || true
chmod +x /home/container/bin/*.php 2>/dev/null || true

if [ ! -f /home/container/start.sh ]; then
    echo "ERROR: start.sh is missing. Set GIT_REPO or rebuild nestcp-webhost image."
    exit 1
fi

START="${STARTUP:-bash /home/container/start.sh}"
PARSED="$(echo "${START}" | sed -e 's/{{/${/g' -e 's/}}/}/g' | eval echo "$(cat -)")"
printf "\033[1m\033[33mcontainer@pterodactyl~\033[0m %s\n" "${PARSED}"

# shellcheck disable=SC2086
exec env ${PARSED}
