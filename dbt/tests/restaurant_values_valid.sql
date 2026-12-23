select *
from {{ ref('stg_restaurants') }}
where latitude < -90
   or latitude > 90
   or longitude < -180
   or longitude > 180
   or avg_prep_time_mins < 0
