import pandas as pd
import sqlite3
import os

RAW_DIR = os.path.join(os.path.dirname(__file__), '..', 'archive (14)')
DB_PATH = os.path.join(os.path.dirname(__file__), '..', 'data', 'olist.db')

CSV_MAP = {
    'orders':              'olist_orders_dataset.csv',
    'order_items':         'olist_order_items_dataset.csv',
    'customers':           'olist_customers_dataset.csv',
    'products':            'olist_products_dataset.csv',
    'sellers':             'olist_sellers_dataset.csv',
    'order_reviews':       'olist_order_reviews_dataset.csv',
    'order_payments':      'olist_order_payments_dataset.csv',
    'geolocation':         'olist_geolocation_dataset.csv',
    'category_translation':'product_category_name_translation.csv',
}

def load():
    conn = sqlite3.connect(DB_PATH)
    print(f"Database: {os.path.abspath(DB_PATH)}\n")
    print(f"{'Table':<25} {'Rows':>8}")
    print("-" * 35)
    for table, filename in CSV_MAP.items():
        path = os.path.join(RAW_DIR, filename)
        df = pd.read_csv(path, low_memory=False)
        df.to_sql(table, conn, if_exists='replace', index=False)
        print(f"{table:<25} {len(df):>8,}")
    conn.close()
    print("\nAll tables loaded successfully.")

if __name__ == '__main__':
    load()
