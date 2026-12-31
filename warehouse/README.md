# Data warehouse (PostgreSQL)

Part 3 of the platform is a sales warehouse with two databases:

- `softcart`: the star schema design.
- `staging`: the improved schema supplied by the course, loaded with 300,000 sales.

## Run it

Set `POSTGRES_PASSWORD` and `PGADMIN_PASSWORD` in `.env`, then run from the repository root:

```sh
docker compose up -d --wait postgres pgadmin

# Create the star schema design.
docker compose exec -T postgres psql -U warehouse_user -d softcart < warehouse/softcart_schema.sql
```

```sh
# Download the data.
mkdir -p data/warehouse
base=https://cf-courses-data.s3.us.cloud-object-storage.appdomain.cloud/IBM-DB0321EN-SkillsNetwork/datawarehousing
for name in DimDate DimCategory DimCountry FactSales; do
    curl -fL -o "data/warehouse/$name.csv" "$base/$name.csv"
done

# Create and load the staging tables.
docker compose exec -T postgres psql -U warehouse_user -d staging < warehouse/staging_schema.sql
./warehouse/load_staging.sh

# Show the first five rows of each table.
docker compose exec -T postgres psql -U warehouse_user -d staging < warehouse/first_rows.sql
```

```sh
# Run the grouping sets, rollup and cube queries.
docker compose exec -T postgres psql -U warehouse_user -d staging < warehouse/queries.sql
```

```sh
# Create and show the total sales per country.
docker compose exec -T postgres psql -U warehouse_user -d staging < warehouse/sales_per_country.sql
```

Open pgAdmin at <http://localhost:5050>. Log in as `admin@example.com` with
`PGADMIN_PASSWORD`, then connect to "SoftCart warehouse" with `POSTGRES_PASSWORD`.

## Star schema design

```mermaid
classDiagram
    direction TB
    softcartDimDate "1" --> "*" softcartFactSales
    softcartDimCountry "1" --> "*" softcartFactSales
    softcartFactSales "*" <-- "1" softcartDimCategory
    softcartFactSales "*" <-- "1" softcartDimItem
    class softcartFactSales {
        orderid PK
        dateid FK
        categoryid FK
        itemid FK
        countryid FK
        price
    }
    class softcartDimDate {
        dateid PK
        date
        year
        quarter
        quartername
        month
        monthname
        day
        weekday
        weekdayname
    }
    class softcartDimCategory {
        categoryid PK
        category
    }
    class softcartDimItem {
        itemid PK
        item
    }
    class softcartDimCountry {
        countryid PK
        country
    }
```

One fact row is one order. The date dimension supports yearly, quarterly, monthly,
daily and weekday reports. The `staging` schema has no item dimension, because the
supplied sales file has no item column.

## Good to know

- The load runs in one transaction: if any row is invalid, no table is filled.
- The schema scripts run once, and the load refuses to run twice.
- `staging_schema.sql` follows the course's schema, with foreign keys and required columns
  added.
- The course publishes two copies of `DimDate.csv`. The one in its `data/` folder has day
  and month swapped in 264 dates, so this project uses the correct copy.
- After loading new sales, refresh the view:
  `REFRESH MATERIALIZED VIEW total_sales_per_country;`
- The services are in the `warehouse` Compose profile. To remove their containers, run
  `docker compose --profile warehouse down`.
