# SQL Data Analytics Project

Exploratory data analysis, advanced analytics and reporting views on a sales data warehouse, built in **SQL Server (T-SQL)**.

The project takes a "gold layer" star schema (customers, products, sales) and answers business questions step by step: what the data contains, how sales change over time, which products and customers matter most, and finally turns the results into two reusable reporting views.

---

## Table of Contents

1. [Project Overview](#project-overview)
2. [Dataset](#dataset)
3. [Repository Structure](#repository-structure)
4. [Tools and Skills Used](#tools-and-skills-used)
5. [How to Run](#how-to-run)
6. [What Each Script Does](#what-each-script-does)
7. [Key Findings](#key-findings)
8. [Report Views](#report-views)
9. [Assumptions and Notes](#assumptions-and-notes)
10. [Credits and License](#credits-and-license)
11. [Author](#author)

---

## Project Overview

**Business questions this project answers**

- What does the database contain, and how clean is it?
- How many customers, products, orders and how much revenue are there?
- Which categories, products and countries drive the business?
- How do sales change month by month and year by year?
- Which customers are VIP, regular or new, and which products are high or low performers?

**Approach:** follow a roadmap from simple to advanced, then package the results into views that a BI tool (Power BI, Tableau) can connect to.

```
Database Exploration -> Dimension Exploration -> Date Exploration -> Measure Exploration
        -> Magnitude -> Ranking -> Change Over Time -> Cumulative -> Performance
        -> Part-to-Whole -> Data Segmentation -> Customer Report + Product Report
```

---

## Dataset

Three tables in the `gold` schema (star schema):

| Table | Type | Rows | Description |
|---|---|---|---|
| `gold.dim_customers` | Dimension | 18,484 | Customer name, country, gender, marital status, birthdate |
| `gold.dim_products` | Dimension | 295 | Product name, category, subcategory, cost, product line |
| `gold.fact_sales` | Fact | 60,398 | One row per order line: order number, dates, quantity, price, sales amount |

**Relationships**

```
dim_customers (customer_key) 1 ---< fact_sales >--- 1 dim_products (product_key)
```

- Sales period: **29 Dec 2010 to 28 Jan 2014** (about 3 years)
- Currency: dataset values only, no currency is stated in the source

---

## Repository Structure

```
sql-data-analytics-project/
├── README.md
├── LICENSE
├── datasets/
│   ├── gold.dim_customers.csv
│   ├── gold.dim_products.csv
│   └── gold.fact_sales.csv
├── scripts/
│   ├── 00_init_database.sql
│   ├── 01_eda.sql
│   ├── 02_advanced_analytics.sql
│   ├── 03_report_customers.sql
│   └── 04_report_products.sql
└── docs/
    └── (screenshots of results)
```

---

## Tools and Skills Used

- **SQL Server** (Express) and **SSMS**
- **T-SQL:** joins, CTEs, subqueries, window functions (`SUM() OVER`, `AVG() OVER`, `LAG`), `CASE` segmentation, `DATETRUNC`, `DATEDIFF`, views, `BULK INSERT`, `UNION ALL`
- **Analytics skills:** exploratory data analysis, ranking, trend and cumulative analysis, year-over-year comparison, part-to-whole analysis, customer and product segmentation, KPI design

---

## How to Run

1. **Install** SQL Server and SSMS.
2. **Download** this repository and keep the folder structure.
3. **Open** `scripts/00_init_database.sql` and update the three `BULK INSERT` file paths so they point to the `datasets` folder on your computer.
4. **Run the scripts in order:** `00` to `04`. Script `00` drops and recreates the `DataWarehouseAnalytics` database, so don't run it against a database you want to keep.
5. **Query the reports:**
   ```sql
   SELECT * FROM gold.report_customer;
   SELECT * FROM gold.report_products;
   ```

---

## What Each Script Does

### `00_init_database.sql`
Creates the `DataWarehouseAnalytics` database and `gold` schema, creates the three tables, and loads the CSV files with `BULK INSERT`.

### `01_eda.sql` (Exploratory Data Analysis)

| Step | Focus | Example questions |
|---|---|---|
| 1 | Database exploration | Which tables and columns exist? |
| 2 | Dimension exploration | Which countries and categories are present? |
| 3 | Date exploration | First and last order date, years of sales, youngest and oldest customer |
| 4 | Measure exploration | Total sales, items sold, average price, total orders, products, customers; one combined key-metrics report with `UNION ALL` |
| 5 | Magnitude analysis | Customers by country and gender, products by category, revenue by category, customer and country |
| 6 | Ranking analysis | Top 5 and bottom 5 products by revenue, 3 customers with the fewest orders |

### `02_advanced_analytics.sql`

| Step | Topic | What it shows |
|---|---|---|
| 7 | Change over time | Monthly sales, customers and quantity with `DATETRUNC` |
| 8 | Cumulative analysis | Running total of sales and moving average price |
| 9 | Performance analysis | Each product's yearly sales vs its own average and vs the previous year (`LAG`) |
| 10 | Part-to-whole | Each category's share of total sales |
| 11 | Data segmentation | Products by cost range; customers into VIP, Regular and New |

### `03_report_customers.sql`
Creates the view `gold.report_customer`: one row per customer, with age group, segment, and KPIs.

### `04_report_products.sql`
Creates the view `gold.report_products`: one row per product, with performance segment and KPIs.

---

## Key Findings

All numbers come from the three CSV files in this repository.

**Business size**

| Measure | Value |
|---|---|
| Total sales | 29,356,250 |
| Items sold | 60,423 |
| Average selling price | 486.04 |
| Total orders | 27,659 |
| Products in catalogue | 295 |
| Customers | 18,484 (all have placed at least one order) |

**What the data says**

- **Bikes dominate revenue:** Bikes generate **96.46%** of sales, Accessories 2.39% and Clothing 1.16%.
- **The top 5 products are all Mountain-200 bikes**, each earning between about 1.29 million and 1.37 million.
- **The weakest sellers are small accessories**, such as Racing Socks, which earn only a few thousand each.
- **Sales grew sharply in 2013:** yearly sales were about 7.08 million in 2011, 5.84 million in 2012 and **16.34 million in 2013**. The best single month was **December 2013 (about 1.87 million)**.
- **Customers are concentrated in a few countries:** the United States has the most customers (7,482), then Australia (3,591), the United Kingdom (1,913), France (1,810), Germany (1,780) and Canada (1,571).
- **Gender is balanced:** about 9,341 male and 9,128 female customers.
- **Customer segments:** 1,653 VIP, 2,200 Regular and 14,629 New customers. Most customers are "New" because they have under 12 months between first and last order.
- **Product segments:** of the 130 products that have sales, 66 are High-Performers, 58 are Mid-Range and 6 are Low-Performers. The other 165 catalogue products have no sales.
- **Cost ranges:** 110 products cost below 100, 101 cost 100 to 500, 45 cost 500 to 1,000 and 39 cost above 1,000.

---

## Report Views

### `gold.report_customer` (one row per customer)

| Column | Meaning |
|---|---|
| `customer_key`, `customer_number`, `customer_name` | Identifiers |
| `age`, `age_group` | Age and band (Under 20, 20-29, 30-39, 40-49, 50 and above) |
| `customer_segment` | VIP: 12+ months of history and sales above 5,000. Regular: 12+ months and 5,000 or less. New: under 12 months |
| `last_order_date`, `recency_in_months` | Months since the last order |
| `total_order`, `total_sales`, `total_quantity`, `total_product` | Totals |
| `lifespan_month` | Months between first and last order |
| `avg_order_value` | Total sales divided by total orders |
| `avg_month_spend` | Total sales divided by lifespan in months |

### `gold.report_products` (one row per product)

| Column | Meaning |
|---|---|
| `product_key`, `product_name`, `category`, `subcategory`, `cost` | Product details |
| `product_segment` | High-Performer: sales above 50,000. Mid-Range: 10,000 to 50,000. Low-Performer: below 10,000 |
| `last_order_date`, `recency` | Months since the last sale |
| `total_order`, `total_sales`, `total_quantity`, `total_customers` | Totals |
| `avg_selling_price` | Average price per unit sold |
| `lifespan` | Months between first and last sale |
| `avg_order_revenue` | Total sales divided by total orders |
| `avg_monthly_revenue` | Total sales divided by lifespan in months |

Both views return **one row per customer or product**. This is checked by comparing the row count with the distinct key count.

---

## Assumptions and Notes

- Rows with no `order_date` (19 rows) are excluded from time-based reports.
- Recency uses `GETDATE()`, so it is measured from today. Because the data ends in January 2014, every recency value is large. To measure from the end of the dataset instead, replace `GETDATE()` with `(SELECT MAX(order_date) FROM gold.fact_sales)`.
- "Sales" and "revenue" mean the same thing here: the `sales_amount` column.
- The 5,000 and 12-month thresholds for customer segments, and the 10,000 and 50,000 thresholds for product segments, are business rules chosen for this project and can be changed.
- Script `00` deletes and recreates the database, so read the warning in its header before running.

---

## Credits and License

This project follows the SQL data analytics course by **Data With Baraa**. The dataset and project roadmap come from his open-source repository, and my analysis, queries and reports were written while working through it. Released under the **MIT License**.

---

## Author

**Abhishek Bhadu**
GitHub: [abhishek33318](https://github.com/abhishek33318)
LinkedIn: (https://www.linkedin.com/in/abhishek-choudhary-b11b69229/)
