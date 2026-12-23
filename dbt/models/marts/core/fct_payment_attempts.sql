select
    payment_id,
    order_id,
    attempt_number,
    created_at,
    updated_at,
    payment_method,
    payment_status,
    amount,
    currency,
    provider_txn_ref
from {{ ref('stg_payments') }}
