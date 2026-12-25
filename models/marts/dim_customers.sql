select
    c.customer_id,
    c.customer_name,
    c.market_segment,
    n.nation_name,
    n.region_name
from {{ ref('stg_customers') }} c
join {{ ref('stg_nations') }} n
  on c.nation_id = n.nation_id
