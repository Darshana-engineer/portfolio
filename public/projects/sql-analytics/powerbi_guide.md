# Power BI Dashboard: Implementation & DAX Guide

This guide walks you through building your **Global Sales & Customer Intelligence Dashboard** in Microsoft Power BI Desktop using the CSV datasets generated in this folder.

---

## 1. Import the Datasets
1. Open **Power BI Desktop**.
2. Click **Get Data** > **Text/CSV**.
3. Import the following four files from your folder:
   - `customers.csv`
   - `products.csv`
   - `orders.csv`
   - `order_items.csv`
4. Click **Load** to import them directly.

---

## 2. Set Up Relationships (Model View)
In the **Model view** (left sidebar), Power BI should automatically detect the relationships. If not, drag and connect:
- `customers(customer_id)` $\rightarrow$ `orders(customer_id)` (1-to-many relationship)
- `products(product_id)` $\rightarrow$ `order_items(product_id)` (1-to-many relationship)
- `orders(order_id)` $\rightarrow$ `order_items(order_id)` (1-to-many relationship)

---

## 3. Cohort Retention Analysis (DAX Calculations)

To track retention, we need to find when a customer first ordered and track how many months elapse between subsequent orders.

### Step A: Define Cohort Month (in `customers` table)
Create a **Calculated Column** in the `customers` table to find their first purchase date:
```dax
Cohort Month = 
CALCULATE(
    MIN('orders'[order_date]), 
    ALLEXCEPT('customers', 'customers'[customer_id])
)
```
*Next, format this date to the Start of the Month using year and month parts (since Cohort Month may have duplicate dates across rows):*
```dax
Cohort Start = DATE(YEAR('customers'[Cohort Month]), MONTH('customers'[Cohort Month]), 1)
```

### Step B: Define Order Month (in `orders` table)
Create a **Calculated Column** in the `orders` table:
```dax
Order Month = DATE(YEAR('orders'[order_date]), MONTH('orders'[order_date]), 1)
```

### Step C: Calculate Months Elapsed (in `orders` table)
Create a **Calculated Column** in the `orders` table to find the difference in months:
```dax
Months Elapsed = 
DATEDIFF(
    RELATED('customers'[Cohort Start]), 
    'orders'[Order Month], 
    MONTH
)
```

### Step D: Create Cohort Retention Measures (in `orders` table)
1. **Active Customers Measure**:
   ```dax
   Active Customers = DISTINCTCOUNT('orders'[customer_id])
   ```
2. **Retention Rate % Measure**:
   ```dax
   Retention Rate % = 
   VAR InitialCustomers = 
       CALCULATE(
           [Active Customers], 
           ALLEXCEPT('orders', 'customers'[Cohort Start]), 
           'orders'[Months Elapsed] = 0
       )
   RETURN
       DIVIDE([Active Customers], InitialCustomers, 0)
   ```
   *(Be sure to click on this measure and format it as **Percentage (%)** in the top ribbon!)*

### Step E: Build the Cohort Heatmap Visual
1. Add a **Matrix** visual to your canvas.
2. Drag `customers[Cohort Start]` into the **Rows** (group by month).
3. Drag `orders[Months Elapsed]` into the **Columns** (show Month 0, 1, 2...).
4. Drag `[Retention Rate %]` into the **Values**.
5. Go to the visual properties > **Conditional Formatting** > Turn on **Background Color** for the retention rate field. Set it to scale from light grey to deep violet to create the classic retention triangle!

---

## 4. RFM Customer Segmentation (DAX Calculations)

RFM classifies customers by Recency, Frequency, and Monetary value. Create the following **Calculated Columns** in your `customers` table:

### Step A: Calculate Days Since Last Order (Recency)
```dax
Days Since Last Order = 
VAR LastOrderDate = CALCULATE(MAX('orders'[order_date]), ALLEXCEPT('customers', 'customers'[customer_id]))
RETURN DATEDIFF(LastOrderDate, DATE(2026, 7, 20), DAY)
```
*(Reference date is set to July 20, 2026, to align with the mock data timeline)*

### Step B: Calculate Total Orders (Frequency)
```dax
Total Orders = 
CALCULATE(
    DISTINCTCOUNT('orders'[order_id]), 
    ALLEXCEPT('customers', 'customers'[customer_id])
)
```

### Step C: Calculate Total Spend (Monetary Value)
```dax
Total Spend = 
CALCULATE(
    SUM('orders'[total_amount]), 
    ALLEXCEPT('customers', 'customers'[customer_id])
)
```

### Step D: Assign RFM Scores (1 to 5)
Create calculated columns to rank each metric:
1. **Recency Score** (Shorter days since last purchase is better):
   ```dax
   Recency Score = 
   SWITCH(TRUE(),
       'customers'[Days Since Last Order] <= 30, 5,
       'customers'[Days Since Last Order] <= 60, 4,
       'customers'[Days Since Last Order] <= 90, 3,
       'customers'[Days Since Last Order] <= 120, 2,
       1
   )
   ```
2. **Frequency Score** (More orders is better):
   ```dax
   Frequency Score = 
   SWITCH(TRUE(),
       'customers'[Total Orders] >= 5, 5,
       'customers'[Total Orders] >= 4, 4,
       'customers'[Total Orders] >= 3, 3,
       'customers'[Total Orders] >= 2, 2,
       1
   )
   ```
3. **Monetary Score** (More spending is better):
   ```dax
   Monetary Score = 
   SWITCH(TRUE(),
       'customers'[Total Spend] >= 500, 5,
       'customers'[Total Spend] >= 300, 4,
       'customers'[Total Spend] >= 150, 3,
       'customers'[Total Spend] >= 50, 2,
       1
   )
   ```

### Step E: Define Customer Segments
Create a column to assign a loyalty segment label to each customer:
```dax
Customer Segment = 
SWITCH(TRUE(),
    'customers'[Recency Score] >= 4 && 'customers'[Frequency Score] >= 4, "VIP Champion",
    'customers'[Recency Score] >= 3 && 'customers'[Frequency Score] >= 3, "Loyal Customer",
    'customers'[Recency Score] >= 4 && 'customers'[Frequency Score] = 1, "New Customer",
    'customers'[Recency Score] <= 2 && 'customers'[Frequency Score] >= 3, "At Risk",
    "Lost Customer"
)
```

---

## 5. Visual Styling Guidelines (For a Premium Look)
To make your dashboard look modern and state-of-the-art:
- **Theme**: Use a dark background theme. Set the page background to `#0F172A` (Slate Dark) and card visual backgrounds to `#1E293B` with 1px border.
- **KPI Cards**: Use single-card KPI visual containers at the top showing Total Revenue, Orders, and AOV (Average Order Value).
- **Donut Chart**: Add a donut chart showing the split of customers across your newly created `Customer Segment` column.
- **Table View**: Add a list table visual displaying `Customer Name`, `Last Purchase Date`, `Total Spend`, and `Customer Segment` so users can drill down.
