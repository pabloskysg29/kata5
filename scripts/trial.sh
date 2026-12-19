#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

trial="${1:?Indica el nombre del intento}"
mode="${2:-auto}"
tmp=$(mktemp -d)

pids=()

compose() {
    docker compose -f load-balancer/compose.yaml "$@"
}

cleanup() {
    set +u

    for pid in "${pids[@]}"; do
        if [[ -n "$pid" ]]; then
            kill "$pid" 2>/dev/null || true
        fi
    done

    for pid in "${pids[@]}"; do
        if [[ -n "$pid" ]]; then
            wait "$pid" 2>/dev/null || true
        fi
    done

    compose down
    rm -r "$tmp"
}

trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

start_replica() {
    local id="$1"
    local service="$2"
    local port="$3"

    echo "Arrancando $id en el puerto $port"

    java -jar target/kata5-1.0-SNAPSHOT.jar \
        "$id" 0.0.0.0 "$service" "$port" \
        http://127.0.0.1:8500 > "$tmp/$id.log" 2>&1 &

    last_pid=$!
    pids+=("$last_pid")
}

verify() {
    echo "Esperando actualizacion de Consul y NGINX..."

    for i in {1..25}; do
        if bash scripts/check.sh "$1" "$2" \
            > "$tmp/check.txt" 2>&1; then
            cat "$tmp/check.txt"
            return 0
        fi

        sleep 2
    done

    cat "$tmp/check.txt"
    echo "ERROR: verificacion fallida"
    return 1
}

pause_demo() {
    if [[ "$mode" == "manual" ]]; then
        read -r -p "Pulsa Enter para continuar..." answer
    fi
}

a="$trial-v1-a"
b="$trial-v1-b"
c="$trial-v1-c"
d="$trial-v2-a"
e="$trial-v2-b"

echo "=== $trial ==="

compose up -d --wait

nginx_id=$(compose ps -q nginx)
started=$(docker inspect -f '{{.State.StartedAt}}' "$nginx_id")

echo "=== FASE 1: Cuatro replicas activas ==="

start_replica "$a" fibonacci_service_v1 8081
victim=$last_pid

start_replica "$b" fibonacci_service_v1 8082
start_replica "$d" fibonacci_service_v2 8083
start_replica "$e" fibonacci_service_v2 8084

verify "$a $b" "$d $e"
pause_demo

echo "=== FASE 2: Baja de una replica v1 ==="

kill "$victim"
wait "$victim" || true
pids[0]=""

verify "$b" "$d $e"
pause_demo

echo "=== FASE 3: Alta de una nueva replica v1 ==="

start_replica "$c" fibonacci_service_v1 8085

verify "$b $c" "$d $e"

[[ "$nginx_id" == "$(compose ps -q nginx)" ]]
[[ "$started" == "$(docker inspect -f '{{.State.StartedAt}}' "$nginx_id")" ]]

echo "NGINX sigue siendo el mismo contenedor, sin reinicios."

pause_demo

echo "RESULTADO: $trial completado correctamente"