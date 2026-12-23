select *
from {{ ref('stg_orders') }}
where subtotal_amount < 0
   or delivery_fee < 0
   or discount_amount < 0
   or total_amount < 0
   or (preparing_at is not null and preparing_at < placed_at)
   or (picked_up_at is not null and preparing_at is not null and picked_up_at < preparing_at)
   or (delivered_at is not null and picked_up_at is not null and delivered_at < picked_up_at)
   or (cancelled_at is not null and cancelled_at < placed_at)
