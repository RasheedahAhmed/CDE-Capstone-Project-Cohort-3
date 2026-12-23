with source_rows as (
    select *
    from {{ source('cdebite_raw', 'restaurants') }}
)

select
    nullif(trim(cast(restaurant_id as varchar)), '') as restaurant_id,
    nullif(trim(cast(restaurant_name as varchar)), '') as restaurant_name,
    lower(nullif(trim(cast(cuisine_type as varchar)), '')) as cuisine_type,
    lower(nullif(trim(cast(city as varchar)), '')) as city,
    nullif(trim(cast(street_address as varchar)), '') as street_address,
    try_cast(nullif(trim(cast(latitude as varchar)), '') as decimal(9, 6)) as latitude,
    try_cast(nullif(trim(cast(longitude as varchar)), '') as decimal(9, 6)) as longitude,
    try_cast(nullif(trim(cast(avg_prep_time_mins as varchar)), '') as integer) as avg_prep_time_mins,
    try_cast(nullif(trim(cast(is_active as varchar)), '') as boolean) as is_active,
    try_cast(nullif(trim(cast(created_at as varchar)), '') as timestamp) as created_at,
    try_cast(nullif(trim(cast(updated_at as varchar)), '') as timestamp) as updated_at
from source_rows
