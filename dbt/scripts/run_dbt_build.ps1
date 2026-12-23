$ErrorActionPreference = 'Stop'
Set-Location (Split-Path $PSScriptRoot -Parent)

$env:SNOWFLAKE_ACCOUNT = 'ev56167.eu-west-2.aws'
$env:SNOWFLAKE_USER = 'CDEBITE_DBT'
$env:SNOWFLAKE_DATABASE = 'CDEBITE'
$env:SNOWFLAKE_WAREHOUSE = 'COMPUTE_WH'
$env:SNOWFLAKE_PRIVATE_KEY_PATH = (Join-Path (Get-Location) '.secrets\snowflake_dbt_key.p8')

if (-not (Test-Path $env:SNOWFLAKE_PRIVATE_KEY_PATH)) {
    throw "The dbt private key file is missing: $env:SNOWFLAKE_PRIVATE_KEY_PATH"
}

$securePassphrase = Read-Host 'Enter the Snowflake dbt key passphrase (input is hidden)' -AsSecureString
$bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($securePassphrase)
try {
    $env:SNOWFLAKE_PRIVATE_KEY_PASSPHRASE = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr)
    $dbt = 'C:\Users\HP\cdebite-venv\Scripts\dbt.exe'
    if (-not (Test-Path $dbt)) { throw "dbt executable not found: $dbt" }

    & $dbt debug --profiles-dir .
    if ($LASTEXITCODE -ne 0) { throw 'dbt could not connect. Stop here and share the error text, with secrets removed.' }

    & $dbt build --exclude resource_type:seed --profiles-dir .
    if ($LASTEXITCODE -ne 0) { throw 'dbt build reported errors. Share the output so the failing model or permission can be fixed.' }
}
finally {
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
    Remove-Item Env:\SNOWFLAKE_PRIVATE_KEY_PASSPHRASE -ErrorAction SilentlyContinue
    Remove-Item Env:\SNOWFLAKE_ACCOUNT, Env:\SNOWFLAKE_USER, Env:\SNOWFLAKE_DATABASE, Env:\SNOWFLAKE_WAREHOUSE, Env:\SNOWFLAKE_PRIVATE_KEY_PATH -ErrorAction SilentlyContinue
}
