select *
from {{ ref('stg_users') }}
where updated_at < signup_at
