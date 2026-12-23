"""Validate the first manually exported Google Sheets snapshot."""

import csv
import hashlib
from pathlib import Path

from airflow.operators.python import PythonOperator
from airflow.utils.dates import days_ago

from airflow import DAG


CSV_PATH = Path("/opt/airflow/input/support_refunds_disputes.csv")
EXPECTED_COLUMNS = [
    "ticket_id",
    "order_id",
    "reason",
    "refund_amount",
    "status",
    "created_at",
]


def validate_support_csv():
    if not CSV_PATH.is_file():
        raise FileNotFoundError(f"Expected input file is missing: {CSV_PATH.name}")

    digest = hashlib.sha256()
    with CSV_PATH.open("rb") as source:
        for chunk in iter(lambda: source.read(1024 * 1024), b""):
            digest.update(chunk)

    with CSV_PATH.open("r", encoding="utf-8-sig", newline="") as source:
        reader = csv.DictReader(source)
        if reader.fieldnames != EXPECTED_COLUMNS:
            raise ValueError(
                f"Unexpected CSV columns: {reader.fieldnames}. "
                f"Expected: {EXPECTED_COLUMNS}."
            )

        row_count = 0
        for row_number, row in enumerate(reader, start=2):
            if not row.get("ticket_id", "").strip():
                raise ValueError(f"ticket_id is empty on CSV row {row_number}.")
            row_count += 1

    if row_count == 0:
        raise ValueError("The support CSV has a header but no data rows.")

    print(
        "Support CSV intake validated: "
        f"rows={row_count}, sha256={digest.hexdigest()}, "
        "source=Google Sheets/support_refunds_disputes/Sheet1"
    )


with DAG(
    dag_id="cdebite_support_csv_intake",
    description="Check the exported support/refunds sheet before loading it.",
    start_date=days_ago(1),
    schedule=None,
    catchup=False,
    default_args={"retries": 2},
    tags=["cdebite", "intake", "sheets"],
) as dag:
    PythonOperator(
        task_id="validate_support_csv",
        python_callable=validate_support_csv,
    )
