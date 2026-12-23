select ping_id
from {{ ref('stg_driver_gps_pings') }}
where (latitude is not null and latitude not between -90 and 90)
   or (longitude is not null and longitude not between -180 and 180)
   or (speed_kmh is not null and speed_kmh < 0)
   or (heading_deg is not null and (heading_deg < 0 or heading_deg >= 360))
   or (accuracy_m is not null and accuracy_m < 0)
   or (battery_pct is not null and (battery_pct < 0 or battery_pct > 100))
   or (ping_timestamp is not null and received_at is not null and received_at < ping_timestamp)
