with source_rows as (
    select *
    from {{ source('cdebite_raw', 'marketing_campaigns_promos') }}
)

select
    nullif(trim(cast(campaign_promo_id as varchar)), '') as campaign_promo_id,
    nullif(trim(cast(campaign_name as varchar)), '') as campaign_name,
    upper(nullif(trim(cast(promo_code as varchar)), '')) as promo_code,
    lower(nullif(trim(cast(discount_type as varchar)), '')) as discount_type,
    try_cast(nullif(trim(cast(discount_value as varchar)), '') as decimal(12, 2)) as discount_value,
    try_cast(nullif(trim(cast(min_order_subtotal as varchar)), '') as decimal(12, 2)) as min_order_subtotal,
    try_cast(nullif(trim(cast(start_date as varchar)), '') as date) as start_date,
    try_cast(nullif(trim(cast(end_date as varchar)), '') as date) as end_date,
    case
        when upper(trim(cast(target_city as varchar))) = 'ALL' then 'ALL'
        else lower(nullif(trim(cast(target_city as varchar)), ''))
    end as target_city
from source_rows
