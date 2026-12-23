from datetime import datetime

from airflow.operators.python import PythonOperator

from airflow import DAG


def confirm_airflow_running():
    print("CDEBite Airflow check passed.")


with DAG(
    dag_id="cdebite_airflow_smokecheck",
    start_date=datetime(2024, 1, 1),
    schedule=None,
    catchup=False,
    tags=["cdebite"],
) as dag:
    PythonOperator(
        task_id="confirm_airflow_running",
        python_callable=confirm_airflow_running,
    )
