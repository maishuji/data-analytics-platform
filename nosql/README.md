# Product catalog (MongoDB)

Part 2 of the platform stores the product catalog in the `electronics` collection
of the `catalog` database.

## Run it

Create `.env` first, as described in the [main README](../README.md). Then run from
the repository root:

```sh
mkdir -p data
curl -fL -o data/catalog.json https://cf-courses-data.s3.us.cloud-object-storage.appdomain.cloud/IBM-DB0321EN-SkillsNetwork/nosql/catalog.json
docker compose up -d --wait mongodb

./nosql/import_catalog.sh
docker compose exec -T mongodb mongosh --quiet /scripts/setup.js
docker compose exec -T mongodb mongosh --quiet /scripts/queries.js
./nosql/export_electronics.sh
```

| File | Purpose |
|---|---|
| `import_catalog.sh` | Imports the catalog into an empty collection and checks the count |
| `setup.js` | Lists databases and collections, creates the index on `type` |
| `queries.js` | Shows five documents, counts laptops and 6-inch smart phones, averages smart phone screen sizes |
| `export_electronics.sh` | Exports `_id`, `type` and `model` to `dumps/electronics.csv` |

## Good to know

- The database has no password. Its port is not published, so only containers on the
  Compose network can connect. Do not publish it without adding authentication.
- The import refuses to run twice, and the export never overwrites a file.
- `mongodb` is in the `nosql` Compose profile, so a plain `docker compose up` does not
  start it. To remove its container too, run `docker compose --profile nosql down`.
