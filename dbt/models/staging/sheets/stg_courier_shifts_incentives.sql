with source_rows as (
    select *
    from {{ source('cdebite_raw', 'courier_shifts_incentives') }}
    -- Remove two pre-existing synthetic seed rows that were left in the RAW
    -- table before the live Google Sheets export was appended. Their shift IDs
    -- collide with the live rows, while the live rows use UUID courier IDs.
    where not (
        trim(cast(shift_id as varchar)) = 'SHF-00001'
        and trim(cast(courier_id as varchar)) = 'COU-00001'
    )
      and not (
        trim(cast(shift_id as varchar)) = 'SHF-00002'
        and trim(cast(courier_id as varchar)) = 'COU-00002'
    )
)

select
    nullif(trim(cast(shift_id as varchar)), '') as shift_id,
    nullif(trim(cast(courier_id as varchar)), '') as courier_id,
    lower(nullif(trim(cast(city as varchar)), '')) as city,
    lower(nullif(trim(cast(vehicle_type as varchar)), '')) as vehicle_type,
    try_cast(nullif(trim(cast(shift_start_ts as varchar)), '') as timestamp) as shift_start_at,
    try_cast(nullif(trim(cast(shift_end_ts as varchar)), '') as timestamp) as shift_end_at,
    try_cast(nullif(trim(cast(base_hourly_rate as varchar)), '') as decimal(12, 2)) as base_hourly_rate,
    try_cast(nullif(trim(cast(peak_bonus_per_order as varchar)), '') as decimal(12, 2)) as peak_bonus_per_order
from source_rows
