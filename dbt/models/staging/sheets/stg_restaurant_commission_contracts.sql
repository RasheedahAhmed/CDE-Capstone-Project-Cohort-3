with source_rows as (
    select *
    from {{ source('cdebite_raw', 'restaurant_commission_contracts') }}
)

select
    nullif(trim(cast(contract_id as varchar)), '') as contract_id,
    nullif(trim(cast(restaurant_id as varchar)), '') as restaurant_id,
    nullif(trim(cast(restaurant_name as varchar)), '') as restaurant_name,
    try_cast(nullif(trim(cast(commission_pct as varchar)), '') as decimal(5, 2)) as commission_percent,
    try_cast(nullif(trim(cast(onboarding_fee as varchar)), '') as decimal(12, 2)) as onboarding_fee,
    try_cast(nullif(trim(cast(effective_from as varchar)), '') as date) as effective_from,
    try_cast(nullif(trim(cast(effective_to as varchar)), '') as date) as effective_to
from source_rows
