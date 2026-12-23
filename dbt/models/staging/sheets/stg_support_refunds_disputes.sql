with source_rows as (
    select *
    from {{ source('cdebite_raw', 'support_refunds_disputes') }}
)

select
    nullif(trim(cast(ticket_id as varchar)), '') as ticket_id,
    nullif(trim(cast(order_id as varchar)), '') as order_id,
    lower(nullif(trim(cast(reason as varchar)), '')) as reason,
    try_cast(nullif(trim(cast(refund_amount as varchar)), '') as decimal(12, 2)) as refund_amount,
    lower(nullif(trim(cast(status as varchar)), '')) as status,
    try_cast(nullif(trim(cast(created_at as varchar)), '') as timestamp) as created_at
from source_rows
