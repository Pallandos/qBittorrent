# syntax=docker/dockerfile:1

FROM ubuntu:26.04 AS builder

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        build-essential \
        cmake \
        ninja-build \
        pkg-config \
        libboost-dev \
        libssl-dev \
        zlib1g-dev \
        libtorrent-rasterbar-dev \
        qt6-base-dev \
        qt6-base-private-dev \
        qt6-tools-dev \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /src

COPY . .

RUN cmake -B build -G Ninja \
        -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_INSTALL_PREFIX=/usr \
        -DGUI=OFF \
        -DWEBUI=ON \
        -DTESTING=OFF \
    && cmake --build build -j "$(nproc)" \
    && DESTDIR=/out cmake --install build \
    && strip /out/usr/bin/qbittorrent-nox

FROM ubuntu:26.04 AS runtime

ENV DEBIAN_FRONTEND=noninteractive

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        gosu \
        python3 \
        tzdata \
        libssl3t64 \
        zlib1g \
        libtorrent-rasterbar2.0t64 \
        libqt6core6t64 \
        libqt6network6 \
        libqt6sql6 \
        libqt6sql6-sqlite \
        libqt6xml6; \
    rm -rf /var/lib/apt/lists/*; \
    if getent passwd ubuntu >/dev/null; then userdel ubuntu; fi; \
    if getent group ubuntu >/dev/null; then groupdel ubuntu; fi; \
    groupadd -g 1000 qbittorrent; \
    useradd -u 1000 -g qbittorrent -d /config -s /usr/sbin/nologin qbittorrent; \
    mkdir -p /config /downloads; \
    chown qbittorrent:qbittorrent /config /downloads

COPY --from=builder /out/ /

COPY docker/entrypoint.sh /entrypoint.sh
COPY docker/defaults/qBittorrent.conf /defaults/qBittorrent.conf

RUN chmod +x /entrypoint.sh

ENV HOME=/config \
    XDG_CONFIG_HOME=/config \
    XDG_DATA_HOME=/config

VOLUME ["/config"]

EXPOSE 8080 6881/tcp 6881/udp

HEALTHCHECK --interval=30s --timeout=5s --start-period=30s --retries=3 \
    CMD curl -fsS "http://127.0.0.1:${WEBUI_PORT:-8080}/" >/dev/null || exit 1

ENTRYPOINT ["/entrypoint.sh"]
CMD ["qbittorrent-nox"]
