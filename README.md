# SQL Analytics Cookbook

Ten commented SQL queries that answer common business questions about an e-commerce store: revenue trends, customer value, retention, segmentation and product affinity. Each query is short, runnable, and explains the question it answers.

The queries run on SQLite with no setup beyond Python. The same patterns carry over to Postgres, BigQuery and Snowflake with small date-function changes.

## Quick start

```bash
python data/generate_data.py      # builds ecommerce.db (synthetic, seeded)
python run_queries.py             # runs all 10 queries and prints results
python run_queries.py 05          # run one query by number
```

Requires Python 3.8+ and nothing else (uses the standard-library `sqlite3`).

## The queries

| # | Query | Concepts | Business question |
|---|-------|----------|-------------------|
| 01 | [Monthly revenue and MoM growth](queries/01_monthly_revenue_mom.sql) | CTE, `LAG()` | How is revenue trending? |
| 02 | [Product revenue share](queries/02_product_revenue_share.sql) | `RANK()`, `SUM() OVER ()`, cumulative % | Do a few products drive most revenue? |
| 03 | [Customer value deciles](queries/03_customer_value_deciles.sql) | `NTILE()`, chained CTEs | How concentrated is revenue among customers? |
| 04 | [RFM segmentation](queries/04_rfm_segmentation.sql) | `NTILE()` scoring, `CASE` | Who are the champions and who is at risk? |
| 05 | [Cohort retention](queries/05_cohort_retention.sql) | Cohorts, date arithmetic | Do customers come back after signup? |
| 06 | [3-month moving average](queries/06_moving_average.sql) | Window frames | What is the trend under the noise? |
| 07 | [Repeat rate by channel](queries/07_repeat_rate_by_channel.sql) | Conditional aggregation, `LEFT JOIN` | Which channels bring loyal customers? |
| 08 | [Days between orders](queries/08_days_between_orders.sql) | `LAG() PARTITION BY`, bucketing | When should a win-back email go out? |
| 09 | [Frequently bought together](queries/09_frequently_bought_together.sql) | Self-join, support, lift | Which products are bought together? |
| 10 | [Return rate by category and region](queries/10_return_rate_by_category.sql) | `HAVING`, rate metrics | Where do returns concentrate? |

## Example output

**02: Product revenue share** (the top four products make up about 60% of revenue)

```
rank  name           category     revenue  pct_of_total  cumulative_pct
1     Headphones     Electronics  75042.0  21.9          21.9
2     Keyboard       Electronics  50232.0  14.7          36.6
3     Webcam         Electronics  44604.0  13.0          49.7
4     Monitor Stand  Home Office  33600.0  9.8           59.5
```

**07: Repeat rate by channel** (email and referral customers repeat at about 45%, versus 30-35% for the other channels)

```
channel      customers  repeat_rate_pct  avg_orders  revenue_per_customer
email        213        44.6             1.78        274.71
referral     133        44.4             1.7         269.97
organic      553        35.3             1.45        221.25
social       221        33.0             1.38        196.39
paid_search  380        29.5             1.38        215.68
```

**09: Frequently bought together** (lift above 1 means the pair sells together more than chance predicts)

```
product_a   product_b      orders_together  support_pct  lift
Notebook    Gel Pens (12)  220              8.89         2.04
Ergo Mouse  Keyboard       222              8.97         2.01
Desk Lamp   Monitor Stand  195              7.88         1.91
Webcam      Headphones     214              8.65         1.85
```

## About the data

Everything is **synthetic**. `data/generate_data.py` creates 1,500 customers, about 2,500 orders and a 12-product catalog from a fixed random seed, so the results are reproducible. No real customers, companies or transactions are involved.

I built in a few patterns on purpose so the queries have something to find: email and referral customers repeat more often, and four product pairs are bundled. Month-to-month revenue is otherwise random noise, so read queries 01 and 06 as demonstrations of the technique, not as findings about a real business.

## How this was built

I wrote this with an AI assistant and checked it by running it. Every query was executed against the generated database. One issue came up along the way: the first version of the data had no product affinity, so query 09 returned no pairs with lift above 1. I fixed the generator rather than leave a misleading example.

## Schema

```
customers(customer_id, signup_date, region, channel)
orders(order_id, customer_id, order_date, status)        -- completed | returned | cancelled
order_items(order_id, product_id, quantity)
products(product_id, name, category, unit_price)
```

See [`data/schema.sql`](data/schema.sql).

## License

MIT
