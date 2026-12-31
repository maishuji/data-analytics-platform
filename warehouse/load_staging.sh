#!/usr/bin/env bash
# Load the four CSV files into the empty staging tables, all or nothing.
set -euo pipefail

cd "$(dirname -- "${BASH_SOURCE[0]}")/.."

input_dir="${1:-data/warehouse}"
tables=(DimDate DimCategory DimCountry FactSales)

for table in "${tables[@]}"; do
    if [[ ! -s "$input_dir/$table.csv" ]]; then
        printf 'Error: %s is missing or empty.\n' "$input_dir/$table.csv" >&2
        exit 1
    fi
done

run_psql() {
    docker compose exec -T postgres psql --username=warehouse_user --dbname=staging \
        --no-psqlrc --quiet --set=ON_ERROR_STOP=1 "$@"
}

count_rows() {
    run_psql --tuples-only --no-align --command="SELECT COUNT(*) FROM \"$1\"" </dev/null
}

for table in "${tables[@]}"; do
    existing_rows="$(count_rows "$table")"
    if [[ "$existing_rows" != 0 ]]; then
        printf 'Error: %s already has %s rows; refusing to load twice.\n' "$table" "$existing_rows" >&2
        exit 1
    fi
done

# Dimensions come first because FactSales refers to them.
# awk adds the final newline that some of the files lack.
for table in "${tables[@]}"; do
    printf 'COPY "%s" FROM STDIN WITH (FORMAT csv, HEADER);\n' "$table"
    awk 1 "$input_dir/$table.csv"
    printf '\\.\n'
done | run_psql --single-transaction

for table in "${tables[@]}"; do
    expected_rows="$(awk 'END { print NR - 1 }' "$input_dir/$table.csv")"
    actual_rows="$(count_rows "$table")"
    if [[ "$actual_rows" != "$expected_rows" ]]; then
        printf 'Error: expected %s rows in %s, found %s.\n' "$expected_rows" "$table" "$actual_rows" >&2
        exit 1
    fi
    printf '%s: %s rows\n' "$table" "$actual_rows"
done
run_psql --command='ANALYZE' </dev/null
