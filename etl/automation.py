"""Copy new sales from the MySQL staging database to the PostgreSQL warehouse."""

import os
from contextlib import closing

import mysql.connector
import psycopg2
from psycopg2.extras import execute_values


def connect_mysql():
    return mysql.connector.connect(
        host=os.environ["MYSQL_HOST"],
        user=os.environ["MYSQL_USER"],
        password=os.environ["MYSQL_PASSWORD"],
        database=os.environ["MYSQL_DATABASE"],
    )


def connect_postgres():
    return psycopg2.connect(
        host=os.environ["POSTGRES_HOST"],
        user=os.environ["POSTGRES_USER"],
        password=os.environ["POSTGRES_PASSWORD"],
        dbname=os.environ["POSTGRES_DB"],
    )


def get_last_rowid():
    """Return the last rowid in the PostgreSQL warehouse, or 0 if the table is empty."""
    with closing(connect_postgres()) as connection, connection.cursor() as cursor:
        cursor.execute("SELECT COALESCE(MAX(rowid), 0) FROM sales_data")
        return cursor.fetchone()[0]


def get_latest_records(rowid):
    """Return all MySQL records with a rowid greater than the given one."""
    with closing(connect_mysql()) as connection, closing(connection.cursor()) as cursor:
        cursor.execute(
            "SELECT rowid, product_id, customer_id, quantity "
            "FROM sales_data WHERE rowid > %s ORDER BY rowid",
            (rowid,),
        )
        return cursor.fetchall()


def insert_records(records):
    """Insert all records into the PostgreSQL warehouse, or none if one fails."""
    if not records:
        return
    # "with connection" commits on success and rolls back on error.
    with closing(connect_postgres()) as connection, connection, connection.cursor() as cursor:
        execute_values(
            cursor,
            "INSERT INTO sales_data (rowid, product_id, customer_id, quantity) VALUES %s",
            records,
        )


def main():
    last_row_id = get_last_rowid()
    print("Last row id on production datawarehouse =", last_row_id)

    new_records = get_latest_records(last_row_id)
    print("New rows on staging datawarehouse =", len(new_records))

    insert_records(new_records)
    print("New rows inserted into production datawarehouse =", len(new_records))


if __name__ == "__main__":
    main()
