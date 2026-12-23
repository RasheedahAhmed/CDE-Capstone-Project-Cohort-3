# CDEBite Capstone Data Platform

A data engineering capstone for unifying CDEBite order, payment, restaurant, courier, support, marketing, and telemetry data for analytics. The original assignment brief is preserved at [docs/capstone_brief.md](docs/capstone_brief.md).

## Current implementation

The project target warehouse is Snowflake. The teaching assistant confirmed Redshift is not required and students can choose a warehouse. Snowflake was selected for its fit with the dbt-first project. AWS CLI access is separate: it is needed for the assigned S3 and SSM resources, not for signing in to Snowflake.

The dbt project is connected to Snowflake. Its latest build completed successfully: **21 view models built, 138 data tests passed, 0 warnings, 0 errors** (159 total resources). The build uses synthetic fixtures for the core application data and real exports from three operational Google Sheets: 240 restaurant commission contracts, 5 marketing campaigns/promos, and 3,472 courier shifts/incentives. A duplicate-key check identified two old synthetic courier rows mixed into the RAW table; the staging model now excludes those exact fixture rows and retains the live sheet rows. A `dbt show --select fct_orders` preview returned sample rows from Snowflake. Separately, the assigned S3 source prefixes `cdebite/app_events/` and `cdebite/driver_gps_pings/` were copied through the AWS console into the project data lake at `s3://cdebite-datalake-rashahmed-20261223-4827/raw/source/cdebite/` (62 objects, 13.5 MB, 0 failures). These Parquet objects have not yet been profiled, loaded into Snowflake, or orchestrated by Airflow. The support/refunds sheet CSV is uploaded to the data lake. PostgreSQL is not yet ingested.

Implemented dbt layers include:

- **Staging:** PostgreSQL-shaped Users, Restaurants, Orders, Order_Items, Payments, and Couriers; four Google Sheets; and S3-shaped App_Events and Driver_gps_pings.
- **Intermediate:** order item totals, order support and promotion context, app session summaries, and GPS summaries by order and courier.
- **Core marts:** `dim_users`, `dim_restaurants`, `dim_couriers`, `fct_orders`, and `fct_payment_attempts`.
- **Quality checks:** identifiers, relationships, numeric ranges, timestamps, order and contract rules, and promotion matching outcomes.

Payment attempts are kept as separate rows. Reported support refunds are not described as paid refunds. The app event summary does not claim a conversion funnel until the real event taxonomy is profiled.

## Architecture

```mermaid
flowchart LR
  PG[Supabase PostgreSQL] --> ING[Planned ingestion]
  SHEETS[4 Google Sheets] --> ING
  S3SRC[Source S3 Parquet] --> ING
  ING --> RAW[Raw Parquet in S3]
  ING --> WH[(Snowflake)]
  RAW -. S3 Parquet load pending .-> WH
  WH --> DBT[dbt staging, intermediate, marts]
  AIR[Airflow] -. planned orchestration .-> ING
  AIR -. planned orchestration .-> DBT
  TF[Terraform] -. planned approved resources .-> AWS[AWS]
  CI[GitHub Actions] -. planned checks and image publishing .-> ECR[ECR]
```

The latest Snowflake result validates dbt on synthetic application fixtures plus three real operational Sheets. Terraform provisions the project S3 bucket and configures its remote state. PostgreSQL/S3 ingestion, end-to-end orchestration, container publishing, and CI/CD are still pending. The full design and requirement mapping are in [docs/architecture.md](docs/architecture.md).

## Run the local dbt project

Prerequisites: Python 3.11 and a Snowflake account with a database and warehouse. From the `dbt` directory in PowerShell, set the values from your Snowflake account and run:

```powershell
C:\Users\HP\cdebite-venv\Scripts\python.exe -m pip install -r requirements.txt
Copy-Item .\profiles.yml.example .\profiles.yml
$env:SNOWFLAKE_ACCOUNT = "your-account-identifier"
$env:SNOWFLAKE_USER = "your-snowflake-user"
$env:SNOWFLAKE_DATABASE = "CDEBITE"
$env:SNOWFLAKE_WAREHOUSE = "COMPUTE_WH"
C:\Users\HP\cdebite-venv\Scripts\dbt.exe debug --profiles-dir .
C:\Users\HP\cdebite-venv\Scripts\dbt.exe seed --profiles-dir .
C:\Users\HP\cdebite-venv\Scripts\dbt.exe build --exclude resource_type:seed --profiles-dir .
C:\Users\HP\cdebite-venv\Scripts\dbt.exe show --select fct_orders --profiles-dir .
```

`profiles.yml`, `.secrets/`, and generated target files are local and ignored by Git. The Snowflake profile uses key-pair authentication for the dedicated dbt service user; set its passphrase only in your current PowerShell session. PowerShell environment variables last only for that session. Run `seed` separately before building models so the seed tables exist before their staging models run. The seeds are synthetic fixtures for application data. Three operational Google Sheets are loaded separately into Snowflake RAW tables. The current build excludes seed execution so it does not overwrite loaded data. See [dbt/README.md](dbt/README.md) for model details and [docs/data_inventory.md](docs/data_inventory.md) for known source fields and unresolved questions.

## Project structure

```text
.
├── README.md
├── dbt/
│   ├── models/
│   │   ├── staging/       # source-shaped cleanup and type conversion
│   │   ├── intermediate/  # joins, summaries, reconciliation context
│   │   └── marts/core/    # dimensions and facts
│   ├── seeds/             # synthetic local fixtures only
│   └── tests/             # business-rule checks
└── docs/
    ├── architecture.md
    ├── capstone_brief.md
    ├── capstone_status_presentation.html
    ├── call_runbook.md
    ├── data_contracts.md
    └── data_inventory.md
```

## Remaining work

1. Establish approved AWS CLI/runtime authentication for Airflow and SSM; AWS CLI access is not needed to run the local Snowflake/dbt build. The source S3 data is accessible in the console and has been copied to the project bucket.
2. Profile the copied Parquet files and inspect the real PostgreSQL source; three operational Sheets are already loaded into Snowflake RAW and the support/refunds CSV is in S3. Document load metadata.
3. Implement idempotent extraction and raw Parquet writes for PostgreSQL and Sheets, including an S3 partition lookback for late data.
4. Airflow now has a manual `cdebite_dbt_build` DAG with two retries for Snowflake/dbt validation and model tests. Configure its local Snowflake values in the ignored root `.env`, rebuild the image, and run it from the Airflow UI. Source ingestion, scheduling, and failure notifications are still pending.
5. Docker packaging is defined in `airflow/Dockerfile`. GitHub Actions is configured to check Python syntax, build the Airflow image, and publish `latest` and commit-tagged images to GitHub Container Registry on pushes to `main`. The image job completed successfully on commit `5118bc6`; the overall workflow had a Ruff import-order failure, fixed in the next local commit. Terraform for any remaining approved cloud resources is pending.
6. Profile and load the S3 Parquet and PostgreSQL sources, rerun models, document findings and known limitations, then submit the repository and management presentation.

Open the browser-based [management presentation](docs/capstone_status_presentation.html) and use the arrow keys to navigate. It can also be printed from the browser.
The [call runbook](docs/call_runbook.md) lists the Snowflake and dbt commands used so far and the project file locations. GitHub Actions runs lint and Python syntax checks and publishes the Airflow image to GitHub Container Registry on pushes to `main`. The image job succeeded on commit `5118bc6`; the later lint issue is fixed locally and awaits the next push.

To configure the Airflow dbt DAG locally, copy `.env.example` to `.env` in the repository root and fill in the Snowflake account identifier and private-key passphrase. Keep `.env` and `dbt/.secrets/` local. From the repository root, rebuild/start Airflow with `docker compose -p cdebite-capstone -f airflow/docker-compose.yaml up -d --build`, then trigger `cdebite_dbt_build` in the Airflow UI. This DAG runs `dbt debug` followed by the existing model/test build; it does not extract source data.

The project guide says “eleven entities” but lists six PostgreSQL tables, two S3 datasets, and four Sheets (12 datasets). That count remains to be confirmed. See the [data inventory](docs/data_inventory.md).

## Security

Do not put AWS credentials, Google service account files, or other secrets in this repository. Use only the approved credential flow and rotate any access key that has been exposed.
