# Docker image

Container image for this qBittorrent fork, built from the source tree and
running the headless `qbittorrent-nox` binary with the Web UI enabled.

## Image

```
ghcr.io/pallandos/qbittorrent:latest
```

The image is published by `.github/workflows/docker-publish.yml` on pushes to
`master`, tags matching `v*`, and manual workflow runs.

## Quick start

```sh
docker compose -f docker/compose.yaml up -d --build
```

Then open `http://<host>:8080`.

On the first start, qBittorrent prints a temporary password for the `admin`
user to the container log:

```sh
docker logs qbittorrent
```

Log in and change the password; otherwise a new temporary password is
generated on every start.

## Volumes

| Path         | Purpose                                              |
| ------------ | ---------------------------------------------------- |
| `/config`    | qBittorrent configuration, resume data and cache     |
| `/downloads` | Default download and incomplete-download directory   |

With the bundled compose file these are `docker/config` and `docker/downloads`.
Both directories are git-ignored.

## Ports

| Port        | Purpose             |
| ----------- | ------------------- |
| `8080/tcp`  | Web UI              |
| `6881/tcp`  | BitTorrent (TCP)    |
| `6881/udp`  | BitTorrent (UDP)    |

If you change `WEBUI_PORT`, publish the same port on both sides of the mapping:
`-p 8123:8123` with `WEBUI_PORT=8123`. qBittorrent compares the `Host` header
port with the port the Web UI listens on, so `-p 8123:8080` is rejected as an
invalid host header.

## Environment variables

| Variable          | Default | Purpose                                                    |
| ----------------- | ------- | ---------------------------------------------------------- |
| `PUID`            | `1000`  | UID the container drops to                                 |
| `PGID`            | `1000`  | GID the container drops to                                 |
| `UMASK`           | `022`   | File creation mask                                         |
| `TZ`              | unset   | Container time zone                                        |
| `WEBUI_PORT`      | unset   | Web UI port; must match the published port                 |
| `TORRENTING_PORT` | unset   | Listening port; must match the published port              |

When `WEBUI_PORT` or `TORRENTING_PORT` is set, the entrypoint passes the value
to `qbittorrent-nox` on every start. That writes the value into preferences, so
change the port through the environment variable rather than through the UI, or
unset the variable if you want the UI setting to stick.

## Running as a non-root user

The image starts as root only to fix ownership of the bind mounts and then drops
to `PUID:PGID` via `gosu`. If you prefer to start it directly as a non-root user,
pass `--user <uid>:<gid>` (or set `user:` in compose) and make sure the host
directories are already writable by that user.

## Building locally

```sh
docker build -f docker/Dockerfile -t qbittorrent:local .
```

## Notes

- The image pre-seeds `WebUI\ServerDomains=*` so the Web UI is reachable via
  `host:8080`. Tighten this in `docker/defaults/qBittorrent.conf` if you expose
  the port to untrusted networks or put it behind a reverse proxy.
- `WEBUI_PORT` and `TORRENTING_PORT` are only passed when set, so the default
  configuration keeps working when you change ports in the UI.
- qBittorrent handles `SIGTERM`; give the container enough time to shut down
  cleanly when it has a large session (`stop_grace_period` in compose).
