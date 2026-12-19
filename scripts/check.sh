#!/usr/bin/env bash
set -euo pipefail

headers=$(mktemp)
trap 'rm -f "$headers"' EXIT

check_group() {
    local version="$1"
    local expected="$2"
    local seen=""
    local body node status i

    echo "Comprobando API $version"

    for i in 1 2 3 4 5 6; do
        body=$(curl -fsS --max-time 3 -D "$headers" \
            "http://127.0.0.1:8080/api/$version/fibonacci/?n=10")

        node=$(awk 'tolower($1)=="x-node:" {
            gsub(/\r/, "", $2)
            print $2
            exit
        }' "$headers")

        status=$(awk 'NR==1 {print $2}' "$headers")

        if [[ "$status" != "200" ]] ||
           [[ "$body" != "[0,1,1,2,3,5,8,13,21,34]" ]]; then
            echo "ERROR: respuesta incorrecta"
            return 1
        fi

        if [[ -z "$node" ]] ||
           [[ " $expected " != *" $node "* ]]; then
            echo "ERROR: replica inesperada: $node"
            return 1
        fi

        seen="$seen $node"

        echo "Peticion $i | HTTP $status | $node | $body"
    done

    if [[ "$(printf '%s\n' $seen | sort -u)" != \
          "$(printf '%s\n' $expected | sort -u)" ]]; then
        echo "ERROR: no han respondido todas las replicas esperadas"
        return 1
    fi

    echo "API $version: OK"
    echo
}

check_group v1 "$1"
check_group v2 "$2"