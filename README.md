# Data Analytics Platform

## Getting Started

Install Docker Engine or Docker Desktop with the Docker Compose v2 plugin, then run from this repository:

```sh
cp .env.example .env
```

Edit `.env` and replace the password placeholders with distinct strong passwords before starting services. Do not commit this file.

```sh
docker compose config --quiet
docker compose up -d --wait --wait-timeout 180
```

Open <http://localhost:8080> and log in as `sales_user` with `MYSQL_PASSWORD` from `.env`. The `sales` database is created on first initialization, without tables.

Then create the table, import the data and add the index:

```sh
mkdir -p data
curl -fL -o data/oltpdata.csv https://cf-courses-data.s3.us.cloud-object-storage.appdomain.cloud/IBM-DB0321EN-SkillsNetwork/oltp/oltpdata.csv
docker compose exec -T mysql sh -c 'MYSQL_PWD="$MYSQL_PASSWORD" exec mysql --user="$MYSQL_USER"' < schema.sql
./load_sales.sh
docker compose exec -T mysql sh -c 'MYSQL_PWD="$MYSQL_PASSWORD" exec mysql --user="$MYSQL_USER" --table' < indexes.sql
```

## Overview

Local implementation of the IBM Data Engineering capstone, starting with Part 1's online transaction processing (OLTP) environment.

Part 1 is complete. It stores the sales transactions in `sales.sales_data`:

| File | Purpose |
|---|---|
| `compose.yaml` | MySQL and phpMyAdmin services |
| `schema.sql` | Database and table definition |
| `load_sales.sh` | Imports the CSV into an empty table; bad data imports nothing |
| `indexes.sql` | Creates and lists the `ts` index on `timestamp` |
| `datadump.sh` | Exports the table to `dumps/sales_data.sql` |

Part 2 is complete. It stores the product catalog in MongoDB: see [nosql/README.md](nosql/README.md).

Part 3 is a PostgreSQL sales warehouse, with a star schema and aggregation queries: see [warehouse/README.md](warehouse/README.md).

Part 4 is a sales dashboard in Looker Studio: see [dashboard/README.md](dashboard/README.md).

Part 5 has two pipelines: an incremental MySQL to PostgreSQL sync, see [etl/README.md](etl/README.md), and an Airflow web log pipeline, see [airflow/README.md](airflow/README.md).

Part 6 analyses search terms and predicts sales with Spark: see [spark/README.md](spark/README.md).

The images use the MySQL 8.4 LTS and phpMyAdmin 5.2 release lines, rather than the course lab's MySQL 8.0.22 and phpMyAdmin 5.0.4. These tags may receive updates; they are not immutable digest pins. Record actual runtime versions when collecting lab evidence.

## Installation

A running Docker daemon and Docker Compose v2 supporting `up --wait` are required. No host MySQL installation is needed. Docker downloads images on first startup, requiring network access and local disk space.

Use the setup commands in Getting Started. If port 8080 is occupied, change `PHPMYADMIN_PORT` in `.env` and use that port in your browser.

MySQL is accessible only to services on the Compose network; its port is not published to the host. phpMyAdmin is bound to IPv4 localhost only. This is a local learning environment, not a production deployment. Credentials are passed through container environment variables and are visible to users with Docker access.

## Usage

```sh
# Inspect service health and recent logs.
docker compose ps
docker compose logs --tail=100 mysql phpmyadmin

# Open a MySQL session; enter MYSQL_PASSWORD when prompted.
docker compose exec mysql mysql --user=sales_user --password sales

# Record the database server version.
docker compose exec mysql mysql --user=sales_user --password --execute='SELECT VERSION();'

# Export the sales table; refuses to overwrite an existing dump.
bash datadump.sh

# Stop and remove containers/network while retaining the database volume.
docker compose down
```

MySQL data persists in the `mysql_data` named volume. Do not run `docker compose down --volumes` unless you intentionally want to delete the local database. A volume is persistence, not a backup.

Initialization variables (including passwords) apply only when the data directory is empty. Changing `.env` does not change existing database accounts; use an authenticated SQL session to rotate passwords and then update `.env` accordingly.

## Development / Testing

Validate Compose configuration without printing resolved credentials:

```sh
docker compose config --quiet
```

After startup, verify service health with `docker compose ps`, log in through phpMyAdmin, and execute `SELECT VERSION();` and `SHOW DATABASES;`. MySQL's health check authenticates as `sales_user` and queries the `sales` database; phpMyAdmin waits for it before starting.

The schema, import and index scripts were checked on an empty database: 2,605 rows imported, identical to the source CSV. `schema.sql` and `indexes.sql` run once; they fail if the table or index already exists. No automated tests are included yet.

Keep downloaded CSVs in ignored `data/` and generated exports in ignored `dumps/`. Keep future SQL source scripts tracked, but do not commit credentials or generated datasets.

## Contributing

Keep changes focused on the current capstone step and include relevant validation results. Use Conventional Commit messages, for example `feat(infra): add local MySQL and phpMyAdmin stack`.

## License

No license has been selected or included in this repository.
