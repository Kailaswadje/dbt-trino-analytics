# dbt-trino-analytics

A small analytics project: **dbt** models running on **Trino**. Trino runs in Docker, reads the built-in
TPC-H sample data (`tpch.tiny`) and dbt builds staging views and mart tables in Trino's `memory` catalog.

## What it does

```
tpch.tiny (source)  ->  staging views  ->  marts (tables)
 customer, orders,      stg_customers      dim_customers
 lineitem, nation,      stg_orders         fct_orders
 region                 stg_lineitems      mart_revenue_by_region_year
                        stg_nations        mart_customer_value
```

- `staging`: renames columns and computes net line revenue (`extendedprice * (1 - discount)`).
- `marts`: a customer dimension (with nation and region), an order fact table with revenue,
  revenue by region and year, and customer lifetime value ranked within each nation (window function).
- Tests: 21 generic tests (`unique`, `not_null`, `relationships`, `accepted_values`) in the yml files,
  plus 2 singular SQL tests in `tests/`:
  - total net revenue in `fct_orders` must reconcile with the staging total
  - no order may have negative revenue

## Verified results

Run on a Windows 11 laptop with Trino 479 (Docker), dbt-core 1.12.8 and dbt-trino 1.12.0 (Python 3.12):

- `dbt debug`: all checks passed, connection OK.
- `dbt build`: **PASS=31, WARN=0, ERROR=0** (4 views, 4 tables, 23 tests), about 15 seconds.
- Row counts: `dim_customers` 1,500, `fct_orders` 15,000, `mart_customer_value` 1,500,
  `mart_revenue_by_region_year` 35.
- Query on the mart through Trino:

```
select region_name, order_year, orders, round(net_revenue,0) as net_revenue
from memory.marts.mart_revenue_by_region_year order by net_revenue desc limit 5
```

| region | year | orders | net revenue (approx.) |
|---|---|---|---|
| MIDDLE EAST | 1993 | 534 | 74.7 M |
| AFRICA | 1995 | 491 | 69.9 M |
| AFRICA | 1994 | 487 | 69.2 M |
| MIDDLE EAST | 1996 | 496 | 68.6 M |
| MIDDLE EAST | 1994 | 501 | 68.2 M |

## Run it yourself

Needs Docker and Python 3.12.

```
docker compose up -d                      # Trino on http://localhost:8082
python -m venv .venv-dbt
.venv-dbt\Scripts\activate                # Linux/macOS: source .venv-dbt/bin/activate
pip install -r requirements.txt
dbt debug --profiles-dir .
dbt build --profiles-dir .
```

Stop it with `docker compose down`.

## Limitations

- Sample data only (TPC-H tiny, ~1.5k customers). This shows the dbt workflow, not production scale.
- The `memory` catalog keeps data in RAM only: tables disappear when the Trino container restarts
  (run `dbt build` again). A real setup would use Hive/Iceberg on object storage.
- Single-node Trino, no authentication, one dbt thread. Local demo only.
- Marts use `on_table_exists: drop` because the memory connector does not do the default rename step.
