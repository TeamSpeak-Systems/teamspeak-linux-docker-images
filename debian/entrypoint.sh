#! /bin/sh
set -e

# anything but the server is started unchanged
case "${1:-ts3server}" in
    ts3server|*/ts3server|-*|*=*) ;;
    *) exec "$@" ;;
esac

# don't start ts3server with root permissions
if [ "$(id -u)" = '0' ]; then
    chown -R ts3server /var/ts3server
    exec setpriv --reuid=ts3server --regid=ts3server --init-groups "$0" "$@"
fi

# usage: file_env VAR
# (will allow for "$XYZ_DB_PASSWORD_FILE" to fill in the value of
# "$XYZ_DB_PASSWORD" from a file, especially for Docker's secrets feature)
file_env() {
    eval "value=\"\${$1:-}\""
    eval "file=\"\${$1_FILE:-}\""
    if [ -n "$file" ]; then
        if [ -n "$value" ]; then
            echo >&2 "error: both $1 and $1_FILE are set (but are exclusive)"
            exit 1
        fi
        value="$(cat "$file")"
        export "$1=$value"
    fi
    unset "$1_FILE" value file
}

file_env 'TS3SERVER_DB_HOST'
file_env 'TS3SERVER_DB_PORT'
file_env 'TS3SERVER_DB_USER'
file_env 'TS3SERVER_DB_PASSWORD'
file_env 'TS3SERVER_DB_NAME'
file_env 'TSSERVER_DATABASE_PASSWORD'
file_env 'TSSERVER_QUERY_ADMIN_PASSWORD'

# 3.13 also read the deny list from its old file name, 3.15.0 does not
denylist=
for arg; do
    case "$arg" in query_ip_denylist=*) denylist="$arg" ;; esac
done
if [ -z "${denylist}${TSSERVER_QUERY_DENY_LIST:-}${TS3SERVER_IP_DENYLIST:-}${TS3SERVER_IP_BLOCKLIST:-}${TS3SERVER_IP_BLACKLIST:-}" ] \
    && [ -f query_ip_blacklist.txt ] && [ ! -e query_ip_denylist.txt ]; then
    export TSSERVER_QUERY_DENY_LIST=query_ip_blacklist.txt
fi

# converts the TS3SERVER_* variables and name=value parameters of the 3.13 image, then starts the server
exec python3 /opt/ts3server/ts3server_migrate.py --entrypoint "$@"
