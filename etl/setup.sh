#!/usr/bin/env bash
# Create and load the two sales databases: sales_staging (MySQL) and sales_production (PostgreSQL).
set -euo pipefail

cd "$(dirname -- "${BASH_SOURCE[0]}")/.."

input_dir="${1:-data/etl}"

for file in sales.sql sales.csv; do
    if [[ ! -s "$input_dir/$file" ]]; then
        printf 'Error: %s is missing or empty.\n' "$input_dir/$file" >&2
        exit 1
    fi
done

run_mysql() {
    docker compose exec -T mysql sh -c \
        'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" exec mysql --user=root --skip-column-names "$@"' sh "$@"
}

run_psql() {
    docker compose exec -T postgres psql --username=warehouse_user --no-psqlrc --quiet \
        --tuples-only --no-align --set=ON_ERROR_STOP=1 "$@"
}

mysql_exists="$(run_mysql --execute="SELECT COUNT(*) FROM information_schema.schemata WHERE schema_name = 'sales_staging'" </dev/null)"
postgres_exists="$(run_psql --dbname=postgres --command="SELECT COUNT(*) FROM pg_database WHERE datname = 'sales_production'" </dev/null)"
if [[ "$mysql_exists" != 0 || "$postgres_exists" != 0 ]]; then
    printf 'Error: sales_staging or sales_production already exists; refusing to load twice.\n' >&2
    exit 1
fi

# If a step fails, remove both databases so that the script can run again.
remove_databases() {
    run_mysql --execute='DROP DATABASE IF EXISTS sales_staging' </dev/null
    run_psql --dbname=postgres --command='DROP DATABASE IF EXISTS sales_production' </dev/null
}
trap remove_databases ERR

run_mysql --execute="CREATE DATABASE sales_staging; GRANT SELECT ON sales_staging.* TO 'sales_user'@'%'" </dev/null
run_mysql sales_staging < "$input_dir/sales.sql"

run_psql --dbname=postgres --command='CREATE DATABASE sales_production' </dev/null
{
    cat etl/production_schema.sql
    printf 'COPY sales_data (rowid, product_id, customer_id, price, quantity, timeestamp) FROM STDIN WITH (FORMAT csv, HEADER);\n'
    # The file has Windows line endings, which COPY would reject before the final line.
    tr -d '\r' < "$input_dir/sales.csv" | awk 1
    printf '\\.\n'
} | run_psql --dbname=sales_production --single-transaction

count='SELECT COUNT(*), MAX(rowid) FROM sales_data'
printf 'MySQL staging (rows, last rowid): %s\n' "$(run_mysql sales_staging --execute="$count" </dev/null | tr '\t' ' ')"
printf 'PostgreSQL production (rows, last rowid): %s\n' "$(run_psql --dbname=sales_production --command="$count" </dev/null | tr '|' ' ')"
