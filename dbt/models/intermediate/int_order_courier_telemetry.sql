select
    order_id,
    courier_id,
    count(*) as gps_ping_count,
    min(ping_timestamp) as first_ping_at,
    max(ping_timestamp) as last_ping_at,
    max(received_at) as latest_ping_received_at,
    avg(speed_kmh) as average_speed_kmh,
    max(speed_kmh) as maximum_speed_kmh,
    avg(accuracy_m) as average_accuracy_m
from {{ ref('stg_driver_gps_pings') }}
where order_id is not null
group by order_id, courier_id
