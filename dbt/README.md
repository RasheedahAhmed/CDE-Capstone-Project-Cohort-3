# Snowflake dbt project

This project uses Snowflake as its selected warehouse. The teaching assistant confirmed Redshift is not required and the warehouse is the student's choice. Snowflake was selected because the project is centered on dbt SQL and dbt provides a Snowflake adapter. Local CSV seeds are synthetic fixtures; they are not exports from Google Sheets, PostgreSQL, or the source S3 bucket.

## Setup

Prerequisites: Python 3.11 and a Snowflake account with a database and warehouse. From this directory in PowerShell, install the adapter, copy the example profile, and set values from your Snowflake account:

```powershell
C:\Users\HP\cdebite-venv\Scripts\python.exe -m pip install -r requirements.txt
Copy-Item .\profiles.yml.example .\profiles.yml
$env:SNOWFLAKE_ACCOUNT = "your-account-identifier"
$env:SNOWFLAKE_USER = "your-snowflake-user"
$env:SNOWFLAKE_DATABASE = "CDEBITE"
$env:SNOWFLAKE_WAREHOUSE = "COMPUTE_WH"
C:\Users\HP\cdebite-venv\Scripts\dbt.exe debug --profiles-dir .
```

Replace the example account identifier, username, database, and warehouse with the values from your Snowflake account. The profile uses a dedicated dbt service user with key-pair authentication. The private key belongs in the ignored `.secrets/` directory; its passphrase should be entered privately into the current PowerShell session and never committed. These environment variables last only for that session. Keep `profiles.yml` out of source control and do not add passwords, private keys, or tokens to this project.

For a new setup, run `C:\Users\HP\cdebite-venv\Scripts\python.exe .\scripts\generate_snowflake_keypair.py` from this directory, then register the printed public key on the Snowflake service user. Point `SNOWFLAKE_PRIVATE_KEY_PATH` at the generated `.secrets\snowflake_dbt_key.p8`. Enter its passphrase privately into `SNOWFLAKE_PRIVATE_KEY_PASSPHRASE`; do not put the passphrase in this file, in Git, or in a screenshot.

## Local workflow

```powershell
dbt debug --profiles-dir .
dbt seed --profiles-dir .
dbt build --exclude resource_type:seed --profiles-dir .
dbt show --select fct_orders --profiles-dir .
```

`dbt seed` loads synthetic Google Sheets, PostgreSQL, and S3-shaped fixtures into the Snowflake `raw` schema. Run seeds separately before the model build so the source-shaped seed tables exist before their staging models run. The staging models use `source()` against those raw relation names, which mirrors the planned warehouse landing tables. `dbt build` creates staging, intermediate, and core dimensional models and runs their generic and singular data tests. The commands above were verified against Snowflake with the synthetic fixtures; they do not represent a run against assigned live source data.

`int_order_support_promo_context` keeps one row per order. It sums the refund amounts recorded in support tickets without assuming every ticket is approved or paid. It matches promo codes by order date, campaign date window, and the restaurant's normalized city, and marks missing, ambiguous, or unavailable-city matches rather than silently choosing one. `int_order_item_summary` groups item lines by order and exposes both recorded line totals and quantity-times-price sums for later reconciliation. Payment staging preserves every attempt rather than collapsing retries into a potentially misleading paid amount. The user and courier staging models normalize emails, cities, statuses, and vehicle types while keeping phone numbers as source text.

The real pipeline must replace these fixtures with source extracts after source access and Google API setup are approved. Do not copy service account secrets into this folder or commit them.

The first core marts are `dim_users`, `dim_restaurants`, `dim_couriers`, `fct_orders`, and `fct_payment_attempts`. Payment attempts remain separate and are not summed into a settled-revenue measure. The Snowflake build passed with the synthetic fixtures: 21 models and 138 data tests passed with no warnings or errors. The 12 seeds were loaded separately. This does not validate the assigned live sources.
