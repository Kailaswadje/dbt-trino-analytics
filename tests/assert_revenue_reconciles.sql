-- Singular test: total net revenue in the mart must equal the staging total.
-- Returns a row (= test failure) if the two differ by more than a cent.
with staged as (
    select sum(net_amount) as total from {{ ref('stg_lineitems') }}
),
marted as (
    select sum(net_revenue) as total from {{ ref('fct_orders') }}
)
select s.total as staged_total, m.total as mart_total
from staged s, marted m
where abs(s.total - m.total) > 0.01
