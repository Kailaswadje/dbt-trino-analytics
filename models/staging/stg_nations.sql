select
    n.nationkey  as nation_id,
    n.name       as nation_name,
    r.name       as region_name
from {{ source('tpch', 'nation') }} n
join {{ source('tpch', 'region') }} r
  on n.regionkey = r.regionkey
