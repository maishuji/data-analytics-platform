#!/usr/bin/env bash
# Export _id, type and model from catalog.electronics to dumps/electronics.csv.
set -euo pipefail

cd "$(dirname -- "${BASH_SOURCE[0]}")/.."

output_file="dumps/electronics.csv"

if [[ -e "$output_file" ]]; then
    printf 'Error: %s already exists; move or remove it before exporting again.\n' "$output_file" >&2
    exit 1
fi

mkdir -p dumps
temporary_file="$(mktemp dumps/.electronics.csv.XXXXXX)"
trap 'rm -f -- "$temporary_file"' EXIT

docker compose exec -T mongodb mongoexport --db catalog --collection electronics \
    --type=csv --fields=_id,type,model > "$temporary_file" </dev/null

expected_docs="$(docker compose exec -T mongodb mongosh --quiet catalog \
    --eval 'db.electronics.countDocuments()' </dev/null)"
actual_docs="$(($(wc -l < "$temporary_file") - 1))"
if [[ "$expected_docs" == 0 || "$actual_docs" != "$expected_docs" ]]; then
    printf 'Error: expected %s documents but exported %s.\n' "$expected_docs" "$actual_docs" >&2
    exit 1
fi

mv -- "$temporary_file" "$output_file"
trap - EXIT
printf 'Export completed: %s (%s documents)\n' "$output_file" "$actual_docs"
