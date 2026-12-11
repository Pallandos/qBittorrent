#!/usr/bin/env bash
set -euo pipefail

PUID="${PUID:-1000}"
PGID="${PGID:-1000}"
umask "${UMASK:-022}"

args=("$@")
if [[ -n "${WEBUI_PORT:-}" ]]; then
    args+=("--webui-port=${WEBUI_PORT}")
fi
if [[ -n "${TORRENTING_PORT:-}" ]]; then
    args+=("--torrenting-port=${TORRENTING_PORT}")
fi

if [[ "$(id -u)" -eq 0 ]]; then
    if [[ "$(id -g qbittorrent)" != "${PGID}" ]]; then
        groupmod -o -g "${PGID}" qbittorrent
    fi
    if [[ "$(id -u qbittorrent)" != "${PUID}" ]]; then
        usermod -o -u "${PUID}" -g "${PGID}" qbittorrent
    fi

    mkdir -p /config/qBittorrent /downloads
    if [[ ! -f /config/qBittorrent/qBittorrent.conf ]]; then
        cp /defaults/qBittorrent.conf /config/qBittorrent/qBittorrent.conf
    fi

    chown -R "${PUID}:${PGID}" /config
    chown "${PUID}:${PGID}" /downloads

    exec gosu qbittorrent "${args[@]}"
fi

# Started with --user: the bind mounts must already be owned by that user.
exec "${args[@]}"
