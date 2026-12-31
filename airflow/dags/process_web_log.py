"""Daily pipeline: extract IP addresses from the web server log, filter them, archive them."""

import os
from datetime import datetime, timedelta

from airflow.providers.standard.operators.bash import BashOperator
from airflow.sdk import DAG

LOG_FILE = os.environ.get("WEBLOG_FILE", "/data/weblog/accesslog.txt")
OUTPUT_DIR = os.environ.get("WEBLOG_OUTPUT_DIR", "/opt/airflow/weblog")

default_args = {
    "owner": "SoftCart data engineering",
    "start_date": datetime(2026, 1, 1),
    "email": ["data-team@example.com"],
    "retries": 1,
    "retry_delay": timedelta(minutes=5),
}

with DAG(
    dag_id="process_web_log",
    description="Extract IP addresses from the web server log, filter one out and archive the rest",
    default_args=default_args,
    schedule="@daily",
    catchup=False,
    # Every run writes the same files, so runs must not overlap.
    max_active_runs=1,
) as dag:
    extract_data = BashOperator(
        task_id="extract_data",
        bash_command=(
            f"mkdir -p {OUTPUT_DIR} && "
            f"cut -d ' ' -f 1 {LOG_FILE} > {OUTPUT_DIR}/extracted_data.txt"
        ),
    )

    # -F and -x match the exact address, not a longer one that contains it.
    transform_data = BashOperator(
        task_id="transform_data",
        bash_command=(
            f"grep -vxF '198.46.149.143' {OUTPUT_DIR}/extracted_data.txt "
            f"> {OUTPUT_DIR}/transformed_data.txt"
        ),
    )

    load_data = BashOperator(
        task_id="load_data",
        bash_command=f"tar -cf {OUTPUT_DIR}/weblog.tar -C {OUTPUT_DIR} transformed_data.txt",
    )

    extract_data >> transform_data >> load_data
