select *
from {{ ref('stg_marketing_campaigns_promos') }}
where discount_value < 0
   or (discount_type = 'percentage' and discount_value > 100)
   or min_order_subtotal < 0
   or start_date > end_date
