#!/usr/bin/env bash
# Import data/catalog.json into the empty catalog.electronics collection.
set -euo pipefail

cd "$(dirname -- "${BASH_SOURCE[0]}")/.."

input_file="${1:-data/catalog.json}"

if [[ ! -s "$input_file" ]]; then
    printf 'Error: %s is missing or empty.\n' "$input_file" >&2
    exit 1
fi

catalog_eval() {
    docker compose exec -T mongodb mongosh --quiet catalog --eval "$1" </dev/null
}

existing_docs="$(catalog_eval 'db.electronics.countDocuments()')"
if [[ "$existing_docs" != 0 ]]; then
    printf 'Error: electronics already has %s documents; refusing to import twice.\n' "$existing_docs" >&2
    exit 1
fi

# The collection was empty, so dropping it after a failure only removes a partial import.
if ! docker compose exec -T mongodb mongoimport --db catalog --collection electronics \
    --stopOnError < "$input_file"; then
    catalog_eval 'db.electronics.drop()' >/dev/null
    printf 'Error: import failed; the partial collection was removed.\n' >&2
    exit 1
fi

# The file holds one JSON document per line.
expected_docs="$(grep -c '[^[:space:]]' "$input_file")"
actual_docs="$(catalog_eval 'db.electronics.countDocuments()')"
if [[ "$actual_docs" != "$expected_docs" ]]; then
    printf 'Error: expected %s documents but electronics has %s.\n' "$expected_docs" "$actual_docs" >&2
    exit 1
fi
printf 'Import completed: %s documents\n' "$actual_docs"
