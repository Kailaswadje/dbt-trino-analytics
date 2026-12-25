select
    orderkey       as order_id,
    linenumber     as line_number,
    quantity,
    extendedprice  as gross_amount,
    discount,
    -- net revenue per line after discount
    extendedprice * (1 - discount) as net_amount
from {{ source('tpch', 'lineitem') }}
