with lines as (
    select
        order_id,
        count(*)         as line_count,
        sum(net_amount)  as net_revenue
    from {{ ref('stg_lineitems') }}
    group by order_id
)
select
    o.order_id,
    o.customer_id,
    o.order_date,
    o.order_status,
    coalesce(l.line_count, 0)    as line_count,
    coalesce(l.net_revenue, 0)   as net_revenue
from {{ ref('stg_orders') }} o
left join lines l
  on o.order_id = l.order_id
