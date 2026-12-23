select order_id, courier_id
from {{ ref('int_order_courier_telemetry') }}
group by order_id, courier_id
having count(*) > 1
