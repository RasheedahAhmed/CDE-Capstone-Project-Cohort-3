with source_rows as (
    select *
    from {{ source('cdebite_raw', 'users') }}
)

select
    nullif(trim(cast(user_id as varchar)), '') as user_id,
    nullif(trim(cast(full_name as varchar)), '') as full_name,
    lower(nullif(trim(cast(email as varchar)), '')) as email,
    nullif(trim(cast(phone_number as varchar)), '') as phone_number,
    lower(nullif(trim(cast(city as varchar)), '')) as city,
    try_cast(nullif(trim(cast(signup_at as varchar)), '') as timestamp) as signup_at,
    lower(nullif(trim(cast(account_status as varchar)), '')) as account_status,
    try_cast(nullif(trim(cast(updated_at as varchar)), '') as timestamp) as updated_at
from source_rows
