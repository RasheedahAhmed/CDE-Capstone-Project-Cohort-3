select *
from {{ ref('stg_restaurant_commission_contracts') }}
where commission_percent < 0
   or commission_percent > 100
   or onboarding_fee < 0
   or effective_from > effective_to
