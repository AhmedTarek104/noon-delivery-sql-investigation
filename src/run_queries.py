import sqlite3
import os
import pandas as pd
from tabulate import tabulate

DB_PATH  = os.path.join(os.path.dirname(__file__), '..', 'data', 'olist.db')
SQL_DIR  = os.path.join(os.path.dirname(__file__), '..', 'sql')
OUT_DIR  = os.path.join(os.path.dirname(__file__), '..', 'outputs')

QUERIES = [
    ('01_delivery_baseline',        'Delivery Late vs On-Time by Month'),
    ('02_delay_vs_satisfaction',    'Review Score by Delivery Status'),
    ('03_delay_vs_retention',       'Repeat Purchase Rate by First-Order Delivery Status'),
    ('04_worst_categories_and_states', 'Worst Categories & States by Late-Delivery Impact'),
    ('05_revenue_at_risk',          'Revenue at Risk from Delay-Driven Churn'),
]

os.makedirs(OUT_DIR, exist_ok=True)
conn = sqlite3.connect(DB_PATH)

for slug, title in QUERIES:
    sql_path = os.path.join(SQL_DIR, f'{slug}.sql')
    csv_path = os.path.join(OUT_DIR, f'{slug}.csv')

    with open(sql_path) as f:
        sql = f.read()

    print(f"\n{'='*70}")
    print(f"  {slug}  |  {title}")
    print('='*70)

    df = pd.read_sql_query(sql, conn)
    df.to_csv(csv_path, index=False)

    print(tabulate(df, headers='keys', tablefmt='psql', showindex=False))
    print(f"\n  Saved -> outputs/{slug}.csv  ({len(df)} rows)")

conn.close()
print("\n\nAll queries complete.")
