select
    orders.order_id,
    orders.user_id,
    orders.restaurant_id,
    orders.courier_id,
    orders.placed_at,
    orders.order_status,
    orders.promo_code,
    orders.restaurant_city,
    orders.subtotal_amount,
    orders.delivery_fee,
    orders.discount_amount,
    orders.total_amount,
    items.item_line_count,
    items.item_quantity,
    items.item_line_total_sum,
    items.quantity_price_sum,
    orders.support_ticket_count,
    orders.tickets_with_refund_amount,
    orders.reported_refund_amount,
    orders.promo_match_status,
    orders.campaign_promo_id,
    orders.campaign_name
from {{ ref('int_order_support_promo_context') }} as orders
left join {{ ref('int_order_item_summary') }} as items
    on orders.order_id = items.order_id
