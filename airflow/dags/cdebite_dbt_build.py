"""Run the existing Snowflake dbt models and data tests from Airflow."""

import os
import subprocess
from pathlib import Path

from airflow.operators.python import PythonOperator
from airflow.utils.dates import days_ago

from airflow import DAG


DBT_DIR = Path("/opt/cdebite/dbt")
DBT_BIN = "/opt/dbt-venv/bin/dbt"
PROFILE_DIR = Path("/tmp/cdebite-dbt-profiles")


def run_dbt_build():
    required = ["SNOWFLAKE_ACCOUNT", "SNOWFLAKE_USER", "SNOWFLAKE_PRIVATE_KEY_PASSPHRASE"]
    missing = [name for name in required if not os.environ.get(name)]
    if missing:
        raise ValueError(
            "Set these local Airflow environment values before running this DAG: "
            + ", ".join(missing)
        )

    example_profile = DBT_DIR / "profiles.yml.example"
    if not example_profile.is_file():
        raise FileNotFoundError(f"dbt profile template is missing: {example_profile}")
    PROFILE_DIR.mkdir(parents=True, exist_ok=True)
    profile_file = PROFILE_DIR / "profiles.yml"
    profile_file.write_text(example_profile.read_text(encoding="utf-8"), encoding="utf-8")

    subprocess.run(
        [DBT_BIN, "debug", "--profiles-dir", str(PROFILE_DIR)],
        cwd=DBT_DIR,
        check=True,
    )
    subprocess.run(
        [
            DBT_BIN,
            "build",
            "--exclude",
            "resource_type:seed",
            "--profiles-dir",
            str(PROFILE_DIR),
            "--target-path",
            "/tmp/cdebite-dbt-target",
        ],
        cwd=DBT_DIR,
        check=True,
    )


with DAG(
    dag_id="cdebite_dbt_build",
    description="Validate Snowflake access, then run CDEBite dbt models and tests.",
    start_date=days_ago(1),
    schedule=None,
    catchup=False,
    default_args={"retries": 2},
    tags=["cdebite", "dbt", "snowflake"],
) as dag:
    PythonOperator(
        task_id="dbt_debug_and_build",
        python_callable=run_dbt_build,
    )
