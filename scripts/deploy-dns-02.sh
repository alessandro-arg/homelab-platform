#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

data_dir=/opt/dns-02

unset DNS02_DATA_DIR DNS02_BIND_ADDRESS DNS02_DNS_PORT DNS02_ADMIN_PORT

compose() {
    docker compose \
        --env-file /dev/null \
        -p dns-02 \
        -f deploy/dns-02/compose.yaml "$@"
}

echo "Preparing AdGuard persistent directories..."

for directory in "$data_dir"/{conf,work}; do
    mkdir -p "$directory"

    if [[ "$(stat -c '%a' "$directory")" != "700" ]]; then
        chmod 0700 "$directory"
    fi
done

echo "Deploying secondary AdGuard..."

compose config --quiet
compose up -d

echo "Waiting for AdGuard web interface..."

ready=false

for _ in {1..30}; do
    if curl --fail --silent --max-time 2 \
        http://127.0.0.1:3001/ >/dev/null; then
        ready=true
        break
    fi

    sleep 1
done

if [[ "$ready" != "true" ]]; then
    echo "AdGuard web interface did not become ready." >&2
    exit 1
fi

configured="$(compose exec -T adguard /bin/sh -ec '
    if [ -s /opt/adguardhome/conf/AdGuardHome.yaml ]; then
        echo yes
    else
        echo no
    fi
' </dev/null)"

if [[ "$configured" == "yes" ]]; then
    echo "Verifying DNS resolution over UDP and TCP..."

    for protocol in +notcp +tcp; do
        answer="$(dig @192.168.188.170 example.com A \
            "$protocol" +time=3 +tries=1 +short)"

        if [[ -z "$answer" ]]; then
            echo "DNS resolution failed: $protocol" >&2
            exit 1
        fi
    done
else
    echo "Initial AdGuard configuration is required."
fi

echo "Secondary AdGuard deployment completed successfully."