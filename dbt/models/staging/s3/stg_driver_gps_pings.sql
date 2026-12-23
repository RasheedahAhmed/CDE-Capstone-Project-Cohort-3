with source_rows as (
    select *
    from {{ source('cdebite_raw', 'driver_gps_pings') }}
)

select
    nullif(trim(cast(ping_id as varchar)), '') as ping_id,
    nullif(trim(cast(courier_id as varchar)), '') as courier_id,
    nullif(trim(cast(order_id as varchar)), '') as order_id,
    try_cast(nullif(trim(cast(ping_timestamp as varchar)), '') as timestamp) as ping_timestamp,
    try_cast(nullif(trim(cast(received_at as varchar)), '') as timestamp) as received_at,
    try_cast(nullif(trim(cast(latitude as varchar)), '') as decimal(9, 6)) as latitude,
    try_cast(nullif(trim(cast(longitude as varchar)), '') as decimal(9, 6)) as longitude,
    try_cast(nullif(trim(cast(speed_kmh as varchar)), '') as decimal(8, 2)) as speed_kmh,
    try_cast(nullif(trim(cast(heading_deg as varchar)), '') as decimal(6, 2)) as heading_deg,
    try_cast(nullif(trim(cast(accuracy_m as varchar)), '') as decimal(8, 2)) as accuracy_m,
    lower(nullif(trim(cast(courier_status as varchar)), '')) as courier_status,
    try_cast(nullif(trim(cast(battery_pct as varchar)), '') as decimal(5, 2)) as battery_pct,
    try_cast(nullif(trim(cast(year as varchar)), '') as integer) as partition_year,
    try_cast(nullif(trim(cast(month as varchar)), '') as integer) as partition_month,
    try_cast(nullif(trim(cast(day as varchar)), '') as integer) as partition_day
from source_rows
