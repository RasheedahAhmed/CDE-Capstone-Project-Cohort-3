select *
from {{ ref('stg_payments') }}
where amount < 0
   or attempt_number <= 0
   or updated_at < created_at
