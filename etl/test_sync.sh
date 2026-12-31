#!/usr/bin/env bash
# Test the sync in a separate, temporary Compose project. Existing data is not touched.
set -euo pipefail

cd "$(dirname -- "${BASH_SOURCE[0]}")/.."

export COMPOSE_PROJECT_NAME="dap-etl-test-$$"
input_dir="$(mktemp -d)"
cleanup() {
    docker compose --profile etl down --volumes --rmi local >/dev/null 2>&1
    rm -rf "$input_dir"
}
trap cleanup EXIT

query_production() {
    docker compose exec -T postgres psql -U warehouse_user -d sales_production -qAtc "$1" </dev/null
}
expect() {
    if [[ "$2" != "$3" ]]; then
        printf 'FAIL: %s: expected "%s", got "%s"\n' "$1" "$3" "$2" >&2
        exit 1
    fi
    printf 'ok: %s\n' "$1"
}
inserted() { docker compose run --rm --quiet-pull etl 2>/dev/null | awk '/inserted/ { print $NF }'; }

cat > "$input_dir/sales.sql" <<'SQL'
CREATE TABLE sales_data (rowid int PRIMARY KEY, product_id int NOT NULL, customer_id int NOT NULL, quantity int NOT NULL);
INSERT INTO sales_data VALUES (1, 10, 100, 1), (2, 20, 200, 2), (3, 30, 300, 3), (4, 40, 400, 4);
SQL
cat > "$input_dir/sales.csv" <<'CSV'
rowid,product_id,customer_id,price,quantity,timestamp
1,10,100,50,1, 2020-01-01 00:00:00
2,20,200,60,2, 2020-01-02 00:00:00
CSV
sed -i 's/$/\r/' "$input_dir/sales.csv" # Like the course file.

docker compose build --quiet etl
docker compose up -d --wait --wait-timeout 180 mysql postgres >/dev/null 2>&1

cp "$input_dir/sales.csv" "$input_dir/good.csv"
printf 'not,a,valid,row\n' >> "$input_dir/sales.csv"
if ./etl/setup.sh "$input_dir" >/dev/null 2>&1; then
    printf 'FAIL: a bad CSV must stop the setup\n' >&2
    exit 1
fi
mv "$input_dir/good.csv" "$input_dir/sales.csv"
./etl/setup.sh "$input_dir" >/dev/null
printf 'ok: setup works again after a failure\n'

expect 'first run inserts the new rows' "$(inserted)" 2
expect 'new rows are complete, old rows unchanged' \
    "$(query_production 'SELECT rowid, product_id, customer_id, quantity, price::int FROM sales_data ORDER BY rowid' | paste -sd ' ')" \
    '1|10|100|1|50 2|20|200|2|60 3|30|300|3|0 4|40|400|4|0'
expect 'second run inserts nothing' "$(inserted)" 0

query_production 'DELETE FROM sales_data'
expect 'empty warehouse gets every row' "$(inserted)" 4

query_production 'DELETE FROM sales_data WHERE rowid > 2; ALTER TABLE sales_data ADD CHECK (rowid <> 4)'
if docker compose run --rm etl >/dev/null 2>&1; then
    printf 'FAIL: a rejected row must stop the sync\n' >&2
    exit 1
fi
expect 'a rejected row inserts nothing' "$(query_production 'SELECT MAX(rowid) FROM sales_data')" 2
