select
    session_id,
    count(distinct user_id) as distinct_user_count,
    count(distinct city) as distinct_city_count,
    count(*) as event_count,
    count(distinct order_id) as distinct_order_count,
    sum(case when promo_code is not null then 1 else 0 end) as events_with_promo_code,
    min(event_timestamp) as first_event_at,
    max(event_timestamp) as last_event_at,
    max(ingested_at) as latest_ingested_at
from {{ ref('stg_app_events') }}
where session_id is not null
group by session_id
