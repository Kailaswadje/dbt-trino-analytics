select
    d.region_name,
    year(f.order_date)       as order_year,
    count(*)                 as orders,
    sum(f.net_revenue)       as net_revenue
from {{ ref('fct_orders') }} f
join {{ ref('dim_customers') }} d
  on f.customer_id = d.customer_id
group by 1, 2
