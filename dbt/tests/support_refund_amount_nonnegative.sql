select *
from {{ ref('stg_support_refunds_disputes') }}
where refund_amount < 0
