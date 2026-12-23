with source_rows as (
    select *
    from {{ source('cdebite_raw', 'order_items') }}
)

select
    nullif(trim(cast(order_item_id as varchar)), '') as order_item_id,
    nullif(trim(cast(order_id as varchar)), '') as order_id,
    nullif(trim(cast(item_name as varchar)), '') as item_name,
    lower(nullif(trim(cast(item_category as varchar)), '')) as item_category,
    try_cast(nullif(trim(cast(quantity as varchar)), '') as integer) as quantity,
    try_cast(nullif(trim(cast(unit_price as varchar)), '') as decimal(12, 2)) as unit_price,
    try_cast(nullif(trim(cast(line_total as varchar)), '') as decimal(12, 2)) as line_total,
    try_cast(nullif(trim(cast(created_at as varchar)), '') as timestamp) as created_at
from source_rows
