select *
from {{ ref('stg_courier_shifts_incentives') }}
where shift_start_at >= shift_end_at
   or base_hourly_rate < 0
   or peak_bonus_per_order < 0
