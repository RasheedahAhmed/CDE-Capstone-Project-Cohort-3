with refunds_by_order as (
    select
        order_id,
        count(*) as support_ticket_count,
        count(refund_amount) as tickets_with_refund_amount,
        sum(refund_amount) as reported_refund_amount
    from {{ ref('stg_support_refunds_disputes') }}
    group by order_id
),

promo_candidates as (
    select
        orders.order_id,
        campaigns.campaign_promo_id,
        campaigns.campaign_name,
        restaurants.city as restaurant_city,
        campaigns.target_city,
        case
            when campaigns.target_city = 'ALL' then 1
            when restaurants.city is not null and campaigns.target_city = restaurants.city then 1
            else 0
        end as is_city_eligible
    from {{ ref('stg_orders') }} as orders
    left join {{ ref('stg_restaurants') }} as restaurants
        on orders.restaurant_id = restaurants.restaurant_id
    left join {{ ref('stg_marketing_campaigns_promos') }} as campaigns
        on orders.promo_code = campaigns.promo_code
        and cast(orders.placed_at as date) between campaigns.start_date and campaigns.end_date
),

promo_match_summary as (
    select
        order_id,
        max(restaurant_city) as restaurant_city,
        sum(case when campaign_promo_id is not null and is_city_eligible = 1 then 1 else 0 end) as promo_match_count,
        sum(case when campaign_promo_id is not null then 1 else 0 end) as promo_code_date_candidate_count,
        max(case when campaign_promo_id is not null and target_city <> 'ALL' then 1 else 0 end) as has_city_specific_candidate,
        max(case when is_city_eligible = 1 then campaign_promo_id end) as campaign_promo_id,
        max(case when is_city_eligible = 1 then campaign_name end) as campaign_name
    from promo_candidates
    group by order_id
),

order_details as (
    select
        orders.*,
        restaurants.city as restaurant_city
    from {{ ref('stg_orders') }} as orders
    left join {{ ref('stg_restaurants') }} as restaurants
        on orders.restaurant_id = restaurants.restaurant_id
)

select
    orders.order_id,
    orders.user_id,
    orders.restaurant_id,
    orders.restaurant_city,
    orders.courier_id,
    orders.promo_code,
    orders.order_status,
    orders.subtotal_amount,
    orders.delivery_fee,
    orders.discount_amount,
    orders.total_amount,
    orders.placed_at,
    coalesce(refunds.support_ticket_count, 0) as support_ticket_count,
    coalesce(refunds.tickets_with_refund_amount, 0) as tickets_with_refund_amount,
    case
        when refunds.order_id is null then 0
        else refunds.reported_refund_amount
    end as reported_refund_amount,
    case
        when orders.promo_code is null then 'no_promo_code'
        when promo.promo_match_count = 1 then 'matched'
        when promo.promo_match_count > 1 then 'ambiguous'
        when promo.promo_code_date_candidate_count > 0
            and promo.has_city_specific_candidate = 1
            and orders.restaurant_city is null then 'restaurant_city_missing'
        else 'unmatched'
    end as promo_match_status,
    coalesce(promo.promo_match_count, 0) as promo_match_count,
    case when promo.promo_match_count = 1 then promo.campaign_promo_id end as campaign_promo_id,
    case when promo.promo_match_count = 1 then promo.campaign_name end as campaign_name
from order_details as orders
left join refunds_by_order as refunds
    on orders.order_id = refunds.order_id
left join promo_match_summary as promo
    on orders.order_id = promo.order_id
