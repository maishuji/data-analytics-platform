# Incremental sales sync

Part 5 of the capstone, first half: `automation.py` copies new sales from MySQL to
PostgreSQL. It reads the last `rowid` in the warehouse, fetches the MySQL rows after it,
and inserts them in one transaction. If one row is rejected, none is inserted.

## Run it

Set the passwords in `.env`, then run from the repository root:

```sh
# Download the data.
mkdir -p data/etl
base=https://cf-courses-data.s3.us.cloud-object-storage.appdomain.cloud
curl -fL -o data/etl/sales.sql "$base/IBM-DB0321EN-SkillsNetwork/ETL/sales.sql"
curl -fL -o data/etl/sales.csv "$base/sales-csv3mo8i5SHvta76u7DzUfhiw.csv"

# Create and load both databases (once).
docker compose up -d --wait mysql postgres
./etl/setup.sh

# Synchronize; run it again at any time.
docker compose run --rm etl
```

The first run inserts 1,650 rows, the second one 0. Both tables then have 13,836 rows.

## Choices and limits

- The MySQL database is `sales_staging`, not `sales` as in the lab: part 1 already has a
  different `sales.sales_data` table. The warehouse database is `sales_production`.
- MySQL has no price or timestamp, so new rows get the lab's defaults: price 0 and the
  time of the sync.
- Only new rows are copied. Changes and deletions in existing rows are not detected.
- Nothing schedules the sync yet.

## Test

```sh
./etl/test_sync.sh
```

It uses a temporary Compose project with its own databases and removes it at the end.
