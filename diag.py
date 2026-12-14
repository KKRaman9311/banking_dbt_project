from databricks.sql import connect

conn = connect(
    server_hostname="dbc-217b5d90-6f85.cloud.databricks.com",
    http_path="/sql/1.0/warehouses/0aa644c795cc95a0",
    access_token="dapi535eab7d0ee8682d2a0a633df5ac0abb",
)
cur = conn.cursor()

def run(title, sql):
    print(f"\n=== {title} ===")
    cur.execute(sql)
    rows = cur.fetchall()
    cols = [d[0] for d in cur.description]
    print(" | ".join(cols))
    for r in rows:
        print(" | ".join(str(x) for x in r))
    print(f"({len(rows)} rows)")

run("1. Orphan customer_keys in fct_transactions (the test failures)", """
    SELECT f.customer_key, COUNT(*) AS n
    FROM `banking_dbt`.`default`.`fct_transactions` f
    LEFT JOIN `banking_dbt`.`default`.`dim_customers` d
      ON f.customer_key = d.customer_key
    WHERE f.customer_key IS NOT NULL AND d.customer_key IS NULL
    GROUP BY f.customer_key
""")

run("2. Which customers do the orphan rows belong to? (via dim_accounts)", """
    SELECT a.customer_id,
           f.customer_key AS fct_key,
           COUNT(*) AS n
    FROM `banking_dbt`.`default`.`fct_transactions` f
    LEFT JOIN `banking_dbt`.`default`.`dim_customers` d
      ON f.customer_key = d.customer_key
    JOIN `banking_dbt`.`default`.`dim_accounts` a
      ON f.account_key = a.account_key
    WHERE f.customer_key IS NOT NULL AND d.customer_key IS NULL
    GROUP BY a.customer_id, f.customer_key
""")

run("3. Does that customer exist in dim_customers with a DIFFERENT key? (stale-key check)", """
    SELECT a.customer_id,
           f.customer_key AS fct_key,
           d2.customer_key AS current_dim_key,
           d2.dbt_valid_from, d2.dbt_valid_to
    FROM `banking_dbt`.`default`.`fct_transactions` f
    JOIN `banking_dbt`.`default`.`dim_accounts` a
      ON f.account_key = a.account_key
    JOIN `banking_dbt`.`default`.`dim_customers` d2
      ON a.customer_id = d2.customer_id
    WHERE f.customer_key IS NOT NULL
      AND f.customer_key NOT IN (SELECT customer_key FROM `banking_dbt`.`default`.`dim_customers`)
    GROUP BY a.customer_id, f.customer_key, d2.customer_key, d2.dbt_valid_from, d2.dbt_valid_to
    LIMIT 20
""")

run("4. dim_customers: rows vs distinct customers (SCD versions)", """
    SELECT COUNT(*) AS rows, COUNT(DISTINCT customer_id) AS customers
    FROM `banking_dbt`.`default`.`dim_customers`
""")

run("5. fct_transactions: rows, distinct keys, null keys", """
    SELECT COUNT(*) AS rows,
           COUNT(DISTINCT customer_key) AS distinct_keys,
           SUM(CASE WHEN customer_key IS NULL THEN 1 ELSE 0 END) AS null_keys
    FROM `banking_dbt`.`default`.`fct_transactions`
""")

run("6. Snapshot: customers with multiple SCD versions", """
    SELECT customer_id, COUNT(*) AS versions
    FROM `banking_dbt`.`snapshots`.`snap_customers`
    GROUP BY customer_id
    HAVING COUNT(*) > 1
    ORDER BY customer_id
    LIMIT 20
""")

cur.close()
conn.close()
