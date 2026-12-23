# CDEBite data platform architecture

## Proposed implementation

This design uses the supplied AWS S3 bucket for source and raw object storage and Snowflake as the analytical warehouse. The teaching assistant confirmed that Redshift is not required and students may choose a warehouse. Snowflake was selected because this project is centered on dbt SQL and dbt provides a Snowflake adapter. Airflow will run in Docker Compose for orchestration. Cloud resources will only be provisioned where the assigned account permissions allow it.

```mermaid
flowchart LR
  PG[Supabase PostgreSQL] -->|incremental extracts| ING[Python ingestion package]
  SHEETS[4 private Google Sheets] -->|initial/static extracts| ING
  S3SRC[Source S3 Parquet partitions] -->|incremental partitions| ING
  ING -->|raw Parquet + load metadata| RAW[(S3 raw bucket)]
  RAW -->|load / query| WH[(Snowflake warehouse)]
  WH --> DBT[dbt transformations]
  AIR[Apache Airflow in Docker] --> ING
  AIR --> DBT
  TF[Terraform] -. provisions .-> RAW
  TF -. provisions .-> ECR[Amazon ECR]
  CI[GitHub Actions] -->|lint, validate, build, push| ECR
```

## Why these choices

- **S3** is the raw data lake. It stores source-shaped Parquet files durably and cheaply, with separate prefixes for source, entity, and extraction date. Each file includes ingestion metadata such as load time and batch identifier.
- **Snowflake** is the selected analytical warehouse. The dbt project uses the dbt-snowflake adapter and a dedicated service user with key-pair authentication. Configure a small warehouse and suspend it when idle; monitor trial credits and usage. dbt debug and a full model/test build have passed against Snowflake using synthetic fixtures. Validation against assigned source data is still pending.
- **Airflow** owns the workflow: extraction, raw writes, warehouse loading, dbt runs, and quality checks. Local Docker Compose keeps development reproducible; the same DAG and application image can be published to ECR.
- **Terraform** defines cloud resources as reviewable code. The remote state bucket and lock configuration will be handled explicitly and bootstrapped before the main infrastructure, because Terraform cannot use a remote state bucket before it exists.
- **GitHub Actions + ECR** provide automated lint/validation and image publishing. We should use GitHub's OIDC federation to AWS instead of storing long-lived AWS access keys in GitHub secrets.

## Data flow and modeling

The ingestion package will have a connector per source family: PostgreSQL tables, S3 Parquet partitions, and Google Sheets. Source rows are retained in a raw layer with extraction metadata. Transformations standardize names, casing, timestamps, identifiers, and nulls in staging models; intermediate models reconcile payment attempts, delivery events, promotions, and operational tracker data; marts expose dimensions and facts for orders, payments, deliveries, customers, restaurants, couriers, promotions, and app funnel events.

Incremental behavior will be source-aware. PostgreSQL uses `updated_at` where available (and a safe overlap window); S3 event data uses partition discovery plus a lookback window for late arrivals; static sheets are snapshotted with a content hash and reloaded only when changed. Writes use deterministic object keys or batch identifiers so retries do not duplicate data.

## Requirements mapping

## Delivery status at submission

| Area | Status | Evidence / remaining work |
| --- | --- | --- |
| Warehouse and dbt | Implemented with synthetic fixtures | Snowflake connection check passed; seeds loaded; 21 models and 138 data tests passed. Re-run after loading real sources. |
| Source ingestion and raw Parquet | In progress | The assigned S3 App_Events and Driver_gps_pings prefixes were copied into the project bucket (62 objects, 13.5 MB). PostgreSQL and Sheets extraction, object profiling, load metadata, and warehouse loading remain. |
| Airflow | Partly implemented | Local Airflow has support CSV validation and a manual Snowflake/dbt build DAG with two retries. Source ingestion, scheduling, and failure notifications remain. |
| Docker and registry | Pending | No project image or registry push is implemented. |
| CI/CD | Partly implemented | GitHub Actions builds and publishes the Airflow image to GitHub Container Registry; the image job succeeded on commit `5118bc6`. The overall run had a Ruff import-order failure, fixed locally and awaiting its rerun. |
| Terraform and remote state | Partly implemented | Terraform provisions the versioned, encrypted, private project data lake bucket and uses an S3 backend with locking. Remaining cloud resources are not yet provisioned. |
| Documentation and presentation | In progress | Project docs and a management presentation summarize implemented scope, limitations, and next steps. |

| Brief requirement | Planned implementation |
| --- | --- |
| Extract all listed sources | Python connectors for PostgreSQL, source S3, and four Sheets |
| Raw object storage in Parquet with load metadata | S3 raw bucket, partitioned by source/entity/load date |
| Central warehouse and dbt | Snowflake with staging, intermediate, and dimensional marts |
| Cleaning, enrichment, trusted data | dbt transformations and data tests; reconciliation checks for retries and late data |
| Airflow orchestration, retries, idempotency, alerts | Dockerized Airflow DAG with task retries, batch tracking, and failure notifications |
| Docker image and cloud registry | Docker image published to ECR |
| CI/CD | GitHub Actions lint/validation, image build, and ECR push using OIDC |
| Terraform and remote state | Terraform for approved cloud resources such as S3 and ECR, with remote state bootstrapped separately; do not provision resources without the required account permission |
| README and management presentation | Architecture/setup/operations documentation plus a presentation with findings |

## Decisions to revisit

1. Confirm the approved AWS CLI sign-in flow and account region before connecting to the source S3 bucket or SSM.
2. Confirm whether the supplied Google Sheets can be copied into an account where API access is permitted.
3. Confirm the GitHub repository/account where the finished work should be submitted. This checkout is the public project brief; do not push credentials or changes there unless ownership and access are confirmed.
