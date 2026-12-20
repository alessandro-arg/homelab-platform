#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

export DNS02_DATA_DIR="$(mktemp -d)"
export DNS02_BIND_ADDRESS="127.0.0.1"
export DNS02_DNS_PORT="1053"
export DNS02_ADMIN_PORT="13001"
export DNS02_BIND_ADDRESS_V6="::1"

mkdir -m 0700 "$DNS02_DATA_DIR"/{conf,work}

compose() {
    docker compose \
        -p "dns-02-smoke-$$" \
        -f deploy/dns-02/compose.yaml "$@"
}

cleanup() {
    local status=$?

    trap - EXIT

    if ! compose down --remove-orphans; then
        echo "Failed to remove test containers." >&2
        exit 1
    fi

    if ! rm -rf -- "$DNS02_DATA_DIR" 2>/dev/null; then
        local image
        image="$(compose config --images adguard)"

        docker run --rm \
            --pull never \
            --network none \
            --user 0:0 \
            --entrypoint /bin/sh \
            --mount "type=bind,src=$DNS02_DATA_DIR,dst=/cleanup" \
            "$image" \
            -c 'chown -R "$1:$2" /cleanup' \
            sh "$(id -u)" "$(id -g)"

        rm -rf -- "$DNS02_DATA_DIR"
    fi

    exit "$status"
}

trap cleanup EXIT

echo "Starting isolated AdGuard instance..."
compose config --quiet
compose up -d

echo "Checking IPv4 and IPv6 DNS port bindings..."

container_id="$(compose ps -q adguard)"

docker inspect "$container_id" \
    --format '{{json .NetworkSettings.Ports}}' \
    | jq -e '
        . as $ports |
        all(["53/tcp", "53/udp"][];
            ($ports[.] | sort_by(.HostIp)) == [
                {"HostIp": "127.0.0.1", "HostPort": "1053"},
                {"HostIp": "::1", "HostPort": "1053"}
            ]
        )
    '

echo "Checking IPv6 network configuration..."

[[ "$(docker network inspect "dns-02-smoke-$$"_default \
    --format '{{.EnableIPv6}}')" == "true" ]]

echo "Checking independent DNS configuration..."

docker inspect "$(compose ps -q adguard)" \
    --format '{{json .HostConfig.Dns}}' \
    | jq -e '. == ["9.9.9.9", "149.112.112.112"]'

echo "Waiting for installation wizard..."

for _ in {1..30}; do
    if curl --fail --silent --max-time 2 \
        http://127.0.0.1:13001/install.html >/dev/null; then
        echo "AdGuard smoke test passed."
        exit 0
    fi

    sleep 1
done

compose logs --tail=50 adguard
echo "AdGuard did not become ready." >&2
exit 1