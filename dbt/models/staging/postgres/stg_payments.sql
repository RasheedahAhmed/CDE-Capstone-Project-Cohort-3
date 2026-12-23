with source_rows as (
    select *
    from {{ source('cdebite_raw', 'payments') }}
)

select
    nullif(trim(cast(payment_id as varchar)), '') as payment_id,
    nullif(trim(cast(order_id as varchar)), '') as order_id,
    lower(nullif(trim(cast(payment_method as varchar)), '')) as payment_method,
    lower(nullif(trim(cast(payment_status as varchar)), '')) as payment_status,
    try_cast(nullif(trim(cast(amount as varchar)), '') as decimal(12, 2)) as amount,
    upper(nullif(trim(cast(currency as varchar)), '')) as currency,
    nullif(trim(cast(provider_txn_ref as varchar)), '') as provider_txn_ref,
    try_cast(nullif(trim(cast(attempt_number as varchar)), '') as integer) as attempt_number,
    try_cast(nullif(trim(cast(created_at as varchar)), '') as timestamp) as created_at,
    try_cast(nullif(trim(cast(updated_at as varchar)), '') as timestamp) as updated_at
from source_rows
