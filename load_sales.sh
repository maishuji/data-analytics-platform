#!/usr/bin/env bash
# Import data/oltpdata.csv into an empty sales.sales_data table and check the result.
set -euo pipefail

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$script_dir"

input_file="${1:-data/oltpdata.csv}"

if [[ ! -s "$input_file" ]]; then
    printf 'Error: %s is missing or empty.\n' "$input_file" >&2
    exit 1
fi

run_mysql() {
    docker compose exec -T mysql sh -c \
        'MYSQL_PWD="$MYSQL_PASSWORD" exec mysql --user="$MYSQL_USER" --database=sales "$@"' sh "$@"
}

count_rows() {
    run_mysql --skip-column-names --batch --execute='SELECT COUNT(*) FROM sales_data' </dev/null
}

existing_rows="$(count_rows)"
if [[ "$existing_rows" != 0 ]]; then
    printf 'Error: sales_data already has %s rows; refusing to import twice.\n' "$existing_rows" >&2
    exit 1
fi

if ! expected_rows="$(awk -F, 'NF != 5 { exit 1 } END { print NR }' "$input_file")"; then
    printf 'Error: every line of %s must have 5 fields.\n' "$input_file" >&2
    exit 1
fi

# LOAD DATA LOCAL turns bad values into warnings, so stage the file as text first.
# The strict INSERT then converts all rows, or fails and imports none.
run_mysql --local-infile=1 --execute="
    CREATE TEMPORARY TABLE sales_staging (
        product_id VARCHAR(64), customer_id VARCHAR(64), price VARCHAR(64),
        quantity VARCHAR(64), sold_at VARCHAR(64)
    );
    LOAD DATA LOCAL INFILE '/dev/stdin' INTO TABLE sales_staging
        FIELDS TERMINATED BY ',';
    INSERT INTO sales_data (product_id, customer_id, price, quantity, \`timestamp\`)
        SELECT product_id, customer_id, price, quantity, sold_at FROM sales_staging;" \
    < "$input_file"

actual_rows="$(count_rows)"
if [[ "$actual_rows" != "$expected_rows" ]]; then
    printf 'Error: expected %s rows but sales_data has %s.\n' "$expected_rows" "$actual_rows" >&2
    exit 1
fi
printf 'Import completed: %s rows\n' "$actual_rows"
