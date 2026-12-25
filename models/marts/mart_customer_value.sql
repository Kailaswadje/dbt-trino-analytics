select
    d.customer_id,
    d.customer_name,
    d.nation_name,
    d.market_segment,
    count(f.order_id)          as orders,
    sum(f.net_revenue)         as lifetime_net_revenue,
    rank() over (
        partition by d.nation_name
        order by sum(f.net_revenue) desc
    )                          as rank_in_nation
from {{ ref('dim_customers') }} d
left join {{ ref('fct_orders') }} f
  on d.customer_id = f.customer_id
group by 1, 2, 3, 4
