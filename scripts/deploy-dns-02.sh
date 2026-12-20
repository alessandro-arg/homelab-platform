#!/usr/bin/env bash

set -euo pipefail

expected_sha="${1:?Expected deployment commit SHA is required}"
repo_dir="${DEPLOY_REPO_DIR:-/opt/homelab-platform}"

cd "$repo_dir"

echo "Checking secondary DNS deployment repository..."

branch="$(git branch --show-current)"
changes="$(git status --porcelain)"
head_sha="$(git rev-parse HEAD)"
remote_sha="$(git rev-parse origin/main)"

if [[ "$branch" != "main" || -n "$changes" ]]; then
    echo "Deployment repository must be on main with a clean working tree." >&2
    exit 1
fi

if [[ "$head_sha" != "$expected_sha" || "$remote_sha" != "$expected_sha" ]]; then
    echo "Deployment repository does not match the validated commit." >&2
    exit 1
fi

data_dir=/opt/dns-02

unset DNS02_DATA_DIR DNS02_BIND_ADDRESS DNS02_BIND_ADDRESS_V6
unset DNS02_DNS_PORT DNS02_ADMIN_PORT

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
if docker network inspect dns-02_default \
    --format '{{.EnableIPv6}}' 2>/dev/null | grep -qx false; then
    echo "Migrating AdGuard network to dual-stack..."
    compose down
fi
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
    echo "Verifying dual-stack DNS resolution over UDP and TCP..."

    for server in \
        192.168.188.170 \
        fd6f:8bc5:5ec:0:dea6:32ff:fe6a:c5dd; do

        for protocol in +notcp +tcp; do
            if ! answer="$(dig @"$server" example.com A \
                "$protocol" +time=3 +tries=1 +short)" \
                || [[ -z "$answer" ]]; then
                echo "DNS resolution failed: $server $protocol" >&2
                exit 1
            fi

            echo "DNS verified: $server $protocol"
        done
    done
else
    echo "Initial AdGuard configuration is required."
fi

echo "Secondary AdGuard deployment completed successfully."