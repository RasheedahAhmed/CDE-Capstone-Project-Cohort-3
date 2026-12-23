with source_rows as (
    select *
    from {{ source('cdebite_raw', 'orders') }}
)

select
    nullif(trim(cast(order_id as varchar)), '') as order_id,
    nullif(trim(cast(user_id as varchar)), '') as user_id,
    nullif(trim(cast(restaurant_id as varchar)), '') as restaurant_id,
    nullif(trim(cast(courier_id as varchar)), '') as courier_id,
    upper(nullif(trim(cast(promo_code as varchar)), '')) as promo_code,
    lower(nullif(trim(cast(order_status as varchar)), '')) as order_status,
    try_cast(nullif(trim(cast(subtotal_amount as varchar)), '') as decimal(12, 2)) as subtotal_amount,
    try_cast(nullif(trim(cast(delivery_fee as varchar)), '') as decimal(12, 2)) as delivery_fee,
    try_cast(nullif(trim(cast(discount_amount as varchar)), '') as decimal(12, 2)) as discount_amount,
    try_cast(nullif(trim(cast(total_amount as varchar)), '') as decimal(12, 2)) as total_amount,
    try_cast(nullif(trim(cast(placed_at as varchar)), '') as timestamp) as placed_at,
    try_cast(nullif(trim(cast(preparing_at as varchar)), '') as timestamp) as preparing_at,
    try_cast(nullif(trim(cast(picked_up_at as varchar)), '') as timestamp) as picked_up_at,
    try_cast(nullif(trim(cast(delivered_at as varchar)), '') as timestamp) as delivered_at,
    try_cast(nullif(trim(cast(cancelled_at as varchar)), '') as timestamp) as cancelled_at,
    try_cast(nullif(trim(cast(updated_at as varchar)), '') as timestamp) as updated_at
from source_rows
