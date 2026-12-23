with source_rows as (
    select *
    from {{ source('cdebite_raw', 'app_events') }}
)

select
    nullif(trim(cast(event_id as varchar)), '') as event_id,
    nullif(trim(cast(session_id as varchar)), '') as session_id,
    nullif(trim(cast(user_id as varchar)), '') as user_id,
    nullif(trim(cast(order_id as varchar)), '') as order_id,
    nullif(trim(cast(restaurant_id as varchar)), '') as restaurant_id,
    lower(nullif(trim(cast(event_name as varchar)), '')) as event_name,
    try_cast(nullif(trim(cast(event_timestamp as varchar)), '') as timestamp) as event_timestamp,
    try_cast(nullif(trim(cast(ingested_at as varchar)), '') as timestamp) as ingested_at,
    upper(nullif(trim(cast(promo_code as varchar)), '')) as promo_code,
    lower(nullif(trim(cast(device_platform as varchar)), '')) as device_platform,
    nullif(trim(cast(app_version as varchar)), '') as app_version,
    lower(nullif(trim(cast(city as varchar)), '')) as city,
    nullif(trim(cast(event_properties as varchar)), '') as event_properties,
    try_cast(nullif(trim(cast(year as varchar)), '') as integer) as partition_year,
    try_cast(nullif(trim(cast(month as varchar)), '') as integer) as partition_month,
    try_cast(nullif(trim(cast(day as varchar)), '') as integer) as partition_day
from source_rows
