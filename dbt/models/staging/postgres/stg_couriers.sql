with source_rows as (
    select *
    from {{ source('cdebite_raw', 'couriers') }}
)

select
    nullif(trim(cast(courier_id as varchar)), '') as courier_id,
    nullif(trim(cast(full_name as varchar)), '') as full_name,
    nullif(trim(cast(phone_number as varchar)), '') as phone_number,
    lower(nullif(trim(cast(city as varchar)), '')) as city,
    lower(nullif(trim(cast(vehicle_type as varchar)), '')) as vehicle_type,
    try_cast(nullif(trim(cast(created_at as varchar)), '') as timestamp) as created_at
from source_rows
