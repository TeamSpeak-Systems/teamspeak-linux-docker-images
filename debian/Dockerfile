FROM debian:trixie-slim

# libmaxminddb-dev: the server loads libmaxminddb.so, which only this package provides
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends ca-certificates libatomic1 libmaxminddb-dev python3-minimal; \
    rm -rf /var/lib/apt/lists/*; \
    groupadd --system --gid 9987 ts3server; \
    useradd --system --uid 9987 --gid ts3server --home-dir /var/ts3server --no-create-home --shell /usr/sbin/nologin ts3server; \
    install -d -o ts3server -g ts3server -m 775 /var/ts3server

ENV PATH="${PATH}:/opt/ts3server" \
    LANG=C.UTF-8 \
    TSSERVER_DATABASE_SQL_PATH=/opt/ts3server/sql/ \
    TSSERVER_QUERY_DOCUMENTATION_PATH=/opt/ts3server/serverquerydocs

LABEL com.teamspeak.title="TeamSpeak 3 Server"
LABEL com.teamspeak.version="3.15.0"
LABEL com.teamspeak.description="TeamSpeak 3 Server on Debian Linux"

ARG TEAMSPEAK_VERSION=3.15.0
ARG TEAMSPEAK_BASE_URL=https://files.teamspeak-services.com/releases/server/${TEAMSPEAK_VERSION}
ARG TEAMSPEAK_CHECKSUM_AMD64=3a5b79c1b921bdb1c1fcfe31595cb46c06ebdcd6de2e21456bfd648ea283e65c
ARG TEAMSPEAK_CHECKSUM_ARM64=a6c2b77d924c848ad31d8d46c51ba21e0ceedd353b3cb0cead9a28080e9630a3

RUN set -eux; \
    arch="$(dpkg --print-architecture)"; \
    case "$arch" in \
        amd64) checksum="$TEAMSPEAK_CHECKSUM_AMD64" ;; \
        arm64) checksum="$TEAMSPEAK_CHECKSUM_ARM64" ;; \
        *) echo >&2 "error: unsupported architecture '$arch'"; exit 1 ;; \
    esac; \
    savedAptMark="$(apt-mark showmanual)"; \
    apt-get update; \
    apt-get install -y --no-install-recommends wget; \
    rm -rf /var/lib/apt/lists/*; \
    wget -nv -O server.tar.gz "${TEAMSPEAK_BASE_URL}/teamspeak3-server_linux_${arch}-${TEAMSPEAK_VERSION}.tar.gz"; \
    echo "${checksum} *server.tar.gz" | sha256sum -c -; \
    mkdir -p /opt/ts3server; \
    tar -xf server.tar.gz --strip-components=1 --no-same-owner -C /opt/ts3server; \
    rm server.tar.gz; \
    apt-mark auto '.*' > /dev/null; \
    apt-mark manual $savedAptMark > /dev/null; \
    apt-get purge -y --auto-remove -o APT::AutoRemove::RecommendsImportant=false; \
    ts3server --version

# setup directory where user data is stored
VOLUME /var/ts3server/
WORKDIR /var/ts3server/

#  9987 default voice
# 10011 server query (raw)
# 10022 server query (ssh)
# 30033 file transport
EXPOSE 9987/udp 10011 10022 30033

COPY entrypoint.sh /opt/ts3server

ENTRYPOINT [ "entrypoint.sh" ]
CMD [ "ts3server" ]
