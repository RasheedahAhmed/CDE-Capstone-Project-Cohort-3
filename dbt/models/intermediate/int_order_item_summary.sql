select
    order_id,
    count(*) as item_line_count,
    sum(quantity) as item_quantity,
    sum(line_total) as item_line_total_sum,
    sum(quantity * unit_price) as quantity_price_sum
from {{ ref('stg_order_items') }}
group by order_id
