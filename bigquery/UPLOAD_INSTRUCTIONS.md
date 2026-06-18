# BigQuery Upload Instructions

Follow these steps to run the full investigation in BigQuery.

---

## Step 1 — Create a Free BigQuery Project

1. Go to https://console.cloud.google.com/
2. Sign in with your Google account
3. Click **Select a project** (top nav bar) → **New Project**
4. Name it something like `noon-delivery-investigation`
5. Click **Create** and wait ~30 seconds

BigQuery has a free tier: 10 GB storage + 1 TB queries/month — more than enough for this dataset.

---

## Step 2 — Create a Dataset

1. In the Google Cloud Console, open the left sidebar and go to **BigQuery**
2. In the BigQuery Explorer panel (left side), click the three dots next to your project name → **Create dataset**
3. Set:
   - **Dataset ID**: `olist`
   - **Data location**: US (multi-region) — pick what's closest to you
   - Leave all other defaults
4. Click **Create dataset**

---

## Step 3 — Upload Each CSV as a Table

Repeat these steps for each of the 9 CSV files in your local `archive (14)/` folder:

| CSV File | Table Name |
|---|---|
| olist_orders_dataset.csv | orders |
| olist_order_items_dataset.csv | order_items |
| olist_customers_dataset.csv | customers |
| olist_products_dataset.csv | products |
| olist_sellers_dataset.csv | sellers |
| olist_order_reviews_dataset.csv | order_reviews |
| olist_order_payments_dataset.csv | order_payments |
| olist_geolocation_dataset.csv | geolocation |
| product_category_name_translation.csv | category_translation |

**For each file:**
1. Click the three dots next to your `olist` dataset → **Create table**
2. Under **Source**, choose **Upload** and select the CSV file
3. Set **File format** to CSV
4. Under **Destination**, set the table name (see table above)
5. Under **Schema**, select **Auto detect**
6. Click **Create table**

---

## Step 4 — Update SQL Files with Your Project and Dataset

In each `.sql` file in this `bigquery/` folder, replace:

```
`YOUR_PROJECT.YOUR_DATASET.table_name`
```

with your actual values, e.g.:

```
`noon-delivery-investigation.olist.table_name`
```

You can do a find-and-replace across all files:
- Find: `YOUR_PROJECT.YOUR_DATASET`
- Replace: `noon-delivery-investigation.olist`

---

## Step 5 — Run Each Query

1. In BigQuery, click **+ Compose new query** (or the SQL editor tab)
2. Paste the contents of each `.sql` file one at a time
3. Click **Run**

Run them in order (01 → 05) since the later ones build on concepts from earlier ones.

---

## Step 6 — Save Queries and Get Shareable Links

1. After running a query, click **Save** → **Save query**
2. Give it a name like `01 Delivery Baseline`
3. To share: click the three dots next to the saved query → **Share** → set access to "Anyone with the link can view"
4. Copy the link and add it to your README.md under the BigQuery links section

---

## Notes

- The `04_worst_categories_and_states.sql` file contains two separate SELECT statements (Part A and Part B). Run each one separately in BigQuery's query editor, or wrap them in a UNION ALL with subqueries if you want a single combined result.
- All queries use standard SQL (not legacy SQL). Make sure BigQuery is in **Standard SQL** mode (the default since 2017 — check the query editor footer).
- Total data size is under 100 MB, well within the free tier limits.
