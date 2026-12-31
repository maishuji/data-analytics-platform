# Web log pipeline

Part 5 of the capstone, second half: the Airflow DAG `process_web_log` runs daily.

| Task | Work | Output |
|---|---|---|
| `extract_data` | Keep the IP address of each log line | `extracted_data.txt` |
| `transform_data` | Remove every `198.46.149.143` | `transformed_data.txt` |
| `load_data` | Archive the result | `weblog.tar` |

## Run it

From the repository root:

```sh
# Download the log.
mkdir -p data/weblog
curl -fL -o data/weblog/accesslog.txt https://cf-courses-data.s3.us.cloud-object-storage.appdomain.cloud/IBM-DB0321EN-SkillsNetwork/ETL/accesslog.txt

# Start Airflow and enable the DAG.
docker compose up -d --wait airflow
docker compose exec airflow airflow dags unpause process_web_log

# Show the runs and the files.
docker compose exec airflow airflow dags list-runs process_web_log
docker compose exec airflow ls -l /opt/airflow/weblog
```

The course log has 10,000 lines; 82 are filtered out and 9,918 are archived.

Open Airflow at <http://localhost:8081> and log in as `admin`. Show the generated password with:

```sh
docker compose exec airflow cat /opt/airflow/admin_password.json
```

## Choices and limits

- `airflow standalone` runs everything in one container with SQLite. It is for local use only.
- Each run reads the whole log and replaces the three files.
- The lab introduction also mentions HTML lines and sizes in MB, but its tasks do not, so
  the DAG follows the tasks.

## Test

```sh
docker compose exec airflow python /opt/airflow/tests/test_process_web_log.py
```
