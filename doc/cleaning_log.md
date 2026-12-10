# Cleaning log
Notebook = notebook/cleaning.ipynb
Raw data = data/

# load check
- loaded 8 tables, skipped geolocation for now
- All row count match the original file

# order table (99,441 row, 8 column)

**Step 1: Change 5 date columns to real dates**
- Why: I need dates for date math.
- Result: all 5 columns show datetime64.

**Step 2: Add `delivery_days`**
- Why: I want the days from purchase to delivery.
- Result: average is 12.6 days.

**Step 3: Add `days_late`**
- Why: I want to compare the delivery date with the promised date. A negative number means early.
- Result: average is -11.2 days.

**Step 4: Add `is_late`**
- Why: I want an easy way to count late orders. 1 = late, 0 = on time, empty = not delivered.
- Result: 7,827 late, 88,649 on time, 2,965 empty.

# Clean review

**Step 1: Change 2 date coloumns to real dates**
- why: I need to sort the review by time

**Step 2: Keep the newest review for each order**
- Why: one review per order stops double counting when i join tables
- Result: rows went from 99,224 to 98,673. I removed 551 rows
**Step 3: I drop column review_comment_title and review_comment_message**
- Why: The comment is not a english word it is a spain word so it hard to understand

# clean order_items (112,650 rows)
**Change `shipping_limit_date` to a real date**
- why: text dates cannot do date math. I need real dates for seller delivery analysis
- result: the column now show datetime64. The row count stayed at 112,650

## Clean products (32,951 rows)

**Step 1: Fix the spelling of 2 column names**
- Why: Olist wrote "lenght". A typo in a column name causes mistakes in SQL.
- Result: product_name_lenght became product_name_length. product_description_lenght became product_description_length.

**Step 2: Fill 610 missing categories with "unknown"**
- Why: empty categories disappear from charts and group counts.
- Result: 610 products now show as "unknown".

## Clean category translation (71 rows)

**Add 3 missing categories**
- Why: pc_gamer, portateis_cozinha_e_preparadores_de_alimentos, and unknown had no English name. A join would show them as empty.
- Result: rows went from 71 to 74.

## Check payments (103,886 rows)

**Step 1: Look at 3 rows with payment type "not_defined"**
- Why: "not_defined" is not a real payment method. I wanted to know what these rows are.
- Result: all 3 rows have a payment value of 0. All 3 orders are canceled.
- Decision: I kept them. They add no money and belong to canceled orders.

## Data quality check
**1.Data orders**
+ check: I check the data that follow the normal order or not (Purchase->Approve->carrier->delivery)
+ found:   
  - Approved before purchase: 0
  - Delivered to customer before purchase: 0
  - Carrier date before purchase: 166
  - Delivered to customer before carrier date: 23
+ Decide: I will kept all row. The first two check are 0. so delivered day has no negative value. The 166 and 23 seem like recording error.but it just a few(less than 0.2%). I do not use carrier in my analsyt because i do not know the true value, so i do not change or delete them

### 2. Order status vs delivery date
+ Checked: whether the order status matches the delivery date.
+ Found:
  - Status is delivered, but no delivery date: 8 orders
  - Status is not delivered, but has a delivery date: 6 orders (all canceled)
+ Decided:   
  - The 8 delivered orders have no date, so is_late is empty. They are skipped when I measure late delivery.
  - The 6 canceled orders have a date, so is_late has a value and they are counted. 6 out of 99,441 orders is very few, so I kept them.

### 3. Price, freight and payment values
+ Checked: whether the money columns have values that do not make sense (zero or negative). Freight means the shipping cost.
+ Found:
  - Price zero or negative: 0 (smallest price is 0.85)
  - Freight negative: 0
  - Freight is zero (free shipping): 383 items
  - Payment zero or negative: 9 payments. 
  - The biggest price is 6735.00 and the biggest freight is 409.68. Both are far above the 75% value in describe().
  - The average price (120.65) is higher than the median (74.99), because a few expensive items pull the average up.
+ Decided: kept all rows.
  - Price and freight have no impossible values, so there is nothing to fix.
  - Free shipping is a normal offer, so it is not an error.
  - The very high prices and freight values look like outliers (values far from the rest), but they can be real, for example an expensive or heavy item. I cannot prove they are wrong, so I did not remove them.
  - The 9 zero-value payments: The payment type are: voucher (6) and not_defined(3).
  - In the analysis, I will use the median for a "typical price", because the average is pulled up by expensive items.
### 4. Orders with no items
- Checked: Check the order with no it
- Found: 775 orders have no items. Status: unavailable 603, canceled 164, created 5, invoiced 2, shipped 1.
- Decided: kept all 775 orders. Most never completed (unavailable or canceled), so no items makes sense. They have no price, so I will calculate revenue from order_items.
## Save clean files

- Saved 8 clean files to data/clean/ with the ending _clean.csv.
- The original files in data/ were not changed.

## Outliers
- Checked: delivery_days and price with box plot
- Found: long tails (max 209.6 days, max 6,735 BRL)
- Decided: kept them. They are real values. use the median for "typical"