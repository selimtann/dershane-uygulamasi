"""Wait for the disposable SQL Server used by GitHub Actions."""

import os
from time import sleep

import pyodbc


def main():
    db_name = os.environ.get("DERSHANE_DB_NAME", "dershane_db")
    if db_name not in {"dershane_db", "dershane_demo"}:
        raise ValueError("This script only initializes disposable CI databases.")
    connection_string = (
        "DRIVER={ODBC Driver 18 for SQL Server};"
        "SERVER=127.0.0.1,1433;DATABASE=master;UID=sa;"
        f"PWD={os.environ['DERSHANE_DB_PASSWORD']};"
        "Encrypt=yes;TrustServerCertificate=yes"
    )
    for attempt in range(35):
        try:
            connection = pyodbc.connect(connection_string, autocommit=True, timeout=3)
        except pyodbc.OperationalError:
            if attempt == 34:
                raise
            sleep(2)
        else:
            break

    try:
        connection.execute(f"IF DB_ID(N'{db_name}') IS NULL CREATE DATABASE [{db_name}]")
    finally:
        connection.close()
    print("Temporary MSSQL database is ready.")


if __name__ == "__main__":
    main()
