# CDEBite capstone call runbook

Use this page to show the TA what is implemented and how the Snowflake dbt run was done. Do not display or send the private key, its passphrase, AWS access keys, or Google credentials.

## Open the project

Project root:

```text
C:\Users\HP\Documents\Codex\2026-12-12\https-github-com-coredataengineers-cde-capstone\work\CDE-Capstone-Project-Cohort-3
```

In PowerShell, the current dbt folder is:

```powershell
Set-Location "C:\Users\HP\Documents\Codex\2026-12-12\https-github-com-coredataengineers-cde-capstone\work\CDE-Capstone-Project-Cohort-3\dbt"
```

## Where the project code is

- `dbt\models\staging\` — cleanup and typing for PostgreSQL-shaped, Sheets-shaped, and S3-shaped inputs.
- `dbt\models\intermediate\` — item totals, support/promo context, app session summaries, and courier telemetry summaries.
- `dbt\models\marts\core\` — `fct_orders`, `fct_payment_attempts`, `dim_users`, `dim_restaurants`, and `dim_couriers`.
- `dbt\tests\` and model YAML files — data quality checks.
- `dbt\seeds\` — synthetic CSV fixtures; these are not extracts from the assigned live sources.
- `dbt\scripts\generate_snowflake_keypair.py` — creates a local encrypted key pair for the dbt service user.
- `docs\architecture.md` — architecture and requirement status.
- `docs\capstone_status_presentation.html` — six-slide management status presentation.

## Snowflake setup performed

In the Snowflake worksheet `CDEBite capstone.sql`, the following setup was run successfully. The public-key value was pasted separately into the final statement in Snowflake and is intentionally not repeated here.

```sql
CREATE ROLE IF NOT EXISTS CDEBITE_DBT_ROLE;
GRANT USAGE ON WAREHOUSE COMPUTE_WH TO ROLE CDEBITE_DBT_ROLE;
GRANT USAGE, CREATE SCHEMA ON DATABASE CDEBITE TO ROLE CDEBITE_DBT_ROLE;

CREATE USER CDEBITE_DBT
  TYPE = SERVICE
  DEFAULT_ROLE = CDEBITE_DBT_ROLE
  DEFAULT_WAREHOUSE = COMPUTE_WH
  DEFAULT_NAMESPACE = CDEBITE.RAW;

GRANT ROLE CDEBITE_DBT_ROLE TO USER CDEBITE_DBT;
ALTER USER CDEBITE_DBT SET RSA_PUBLIC_KEY = '<public key generated locally>';
```

The service user's public key was accepted. dbt connects using the matching private key stored locally under the Git-ignored `dbt\.secrets\` folder. Never open or share that folder on the call.

## PowerShell dbt commands

These commands were run from the `dbt` folder. The account, database, warehouse, username, and key path are configuration values; the private-key passphrase is entered privately and is not included in this file.

```powershell
$env:SNOWFLAKE_ACCOUNT = "EV56167.eu-west-2.aws"
$env:SNOWFLAKE_USER = "CDEBITE_DBT"
$env:SNOWFLAKE_DATABASE = "CDEBITE"
$env:SNOWFLAKE_WAREHOUSE = "COMPUTE_WH"
$env:SNOWFLAKE_PRIVATE_KEY_PATH = (Resolve-Path ".\.secrets\snowflake_dbt_key.p8").Path

# Enter the key passphrase without echoing it to the screen.
$keyPass = Read-Host "Enter private key passphrase" -AsSecureString
$bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($keyPass)
$env:SNOWFLAKE_PRIVATE_KEY_PASSPHRASE = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr)
[Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)

C:\Users\HP\cdebite-venv\Scripts\dbt.exe debug --profiles-dir .
C:\Users\HP\cdebite-venv\Scripts\dbt.exe seed --profiles-dir .
C:\Users\HP\cdebite-venv\Scripts\dbt.exe build --exclude resource_type:seed --profiles-dir .
C:\Users\HP\cdebite-venv\Scripts\dbt.exe show --select fct_orders --profiles-dir .
```

What completed:

- `dbt debug`: all checks passed; Snowflake connection was OK.
- `dbt seed`: 12 synthetic source-shaped CSV seeds loaded.
- `dbt build --exclude resource_type:seed`: 21 models and 138 data tests passed; 0 warnings and 0 errors (159 total).
- `dbt show --select fct_orders`: returned sample order rows from Snowflake.

The seed step is separate because dbt could start model consumers before seed tables existed when both ran in one `dbt build` command.

## AWS access status

Earlier, `aws sts get-caller-identity` returned `NoCredentials`. Do not create or share a new long-lived access key to get around this. Ask the TA for the approved AWS CLI sign-in method, region, and how to verify access to the assigned S3 bucket and SSM parameter. Snowflake access is separate from AWS source access.

## If the TA asks for PowerShell history

The commands from a still-open PowerShell session can be displayed with:

```powershell
Get-History | Format-List Id,CommandLine
```

Review the output before showing or sending it. Do not share any line containing a credential or secret. The local project files and the Snowflake worksheet are usually a clearer record than a full terminal history.
