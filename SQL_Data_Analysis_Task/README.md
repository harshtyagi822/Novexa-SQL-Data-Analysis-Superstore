# 📊 SQL Data Analysis Project — Superstore Sales Dataset

A complete, interview-ready SQL data analysis project built on the classic **Superstore Sales** dataset (9,994 order lines). This project demonstrates practical, end-to-end SQL skills — from **database setup and data import** to **exploratory analysis, business intelligence, and advanced analytics** using subqueries, `CASE`, window functions, and Common Table Expressions (CTEs).

![Status](https://img.shields.io/badge/status-complete-brightgreen)
![Database](https://img.shields.io/badge/database-MySQL%20%7C%20SQLite-blue)
![Rows](https://img.shields.io/badge/rows-9%2C994-orange)

---

## 🧭 Table of Contents

1. [Project Overview](#-project-overview)
2. [Dataset Information](#-dataset-information)
3. [SQL Concepts Used](#-sql-concepts-used)
4. [Business Questions Answered](#-business-questions-answered)
5. [Key Insights](#-key-insights)
6. [Folder Structure](#-folder-structure)
7. [How to Run the Project](#-how-to-run-the-project)
8. [Sample Query Outputs](#-sample-query-outputs)
9. [Interview Skills Demonstrated](#-interview-skills-demonstrated)
10. [License](#-license)

---

## 📌 Project Overview

This project analyzes the business performance of a US-based retail superstore over a **4-year period (2014–2017)**. Using a single orders table, it answers real business questions such as:

- Which products, categories and regions drive the most **revenue and profit**?
- Which areas are **losing money** and why?
- How do **discounts affect profitability**?
- What are the **sales trends** month-over-month and year-over-year?
- Who are the **top customers** and **top products**?

The queries are written with **uppercase SQL keywords**, meaningful aliases, clear comments, and business interpretations so the project reads like professional analyst work.

---

## 📁 Dataset Information

- **Source:** Tableau's publicly available *Sample Superstore* dataset
- **File:** `dataset/superstore.csv`
- **Rows:** 9,994 order lines
- **Columns:** 21 (`Row ID`, `Order ID`, `Order Date`, `Ship Date`, `Ship Mode`, `Customer ID`, `Customer Name`, `Segment`, `Country`, `City`, `State`, `Postal Code`, `Region`, `Product ID`, `Category`, `Sub-Category`, `Product Name`, `Sales`, `Quantity`, `Discount`, `Profit`)
- **Time span:** 2014 – 2017
- **Geography:** United States (4 regions — Central, East, South, West)

### Key Data Facts
| Metric | Value |
|---|---|
| Total sales | ≈ $2.29 Million |
| Total profit | ≈ $286,397 |
| Distinct customers | 793 |
| Distinct products | 1,862 |
| Average order line value | ≈ $229.86 |
| Average order value (AOV) | ≈ $392.00 |

---

## 🛠 SQL Concepts Used

| Category | Concepts |
|---|---|
| **Data Definition** | `CREATE DATABASE`, `CREATE TABLE`, data types, `LOAD DATA INFILE`/`.import` |
| **Exploration** | `SELECT *`, `LIMIT`, `DISTINCT`, `COUNT(*)`, `DESCRIBE` |
| **Filtering** | `WHERE`, `AND`, `OR`, `IN`, `BETWEEN`, `LIKE`, `IS NULL / IS NOT NULL` |
| **Sorting** | `ORDER BY` ASC/DESC, multiple-column sorting |
| **Aggregation** | `SUM`, `AVG`, `MAX`, `MIN`, `COUNT`, `ROUND` |
| **Grouping** | `GROUP BY` (single & multiple columns), `HAVING` |
| **Business Analysis** | Top/bottom N, trends, profit margin, AOV, discount impact, loss-makers |
| **Advanced** | Subqueries (scalar, `FROM`, correlated), `CASE`, `RANK`, `DENSE_RANK`, `ROW_NUMBER`, CTEs, running totals, `LAG`, `PARTITION BY` |

---

## ❓ Business Questions Answered

### Basic Exploration
1. How many order lines are in the dataset? (9,994)
2. What are the distinct segments, regions, categories and ship modes?
3. How many distinct customers and products exist?

### Filtering & Sorting
4. Which West-region orders exceed $500 in sales?
5. Which orders fall in a specific date range (e.g. Q1 2017)?
6. Which products belong to the "Canon" brand?
7. Are there any missing postal codes? (Data-quality check)
8. What are the highest and lowest value order lines?

### Aggregation & Grouping
9. What is total revenue, average order value, and total profit?
10. Which category / sub-category / region / segment drives the most sales?
11. Which category is the most / least profitable?
12. Which sub-categories operate at a loss?

### Business Analysis
13. What are the **Top 10 products by sales and by profit**?
14. What are the **Bottom 10 products by profit** (loss-makers)?
15. What is the **monthly and yearly sales trend**?
16. What is the **profit margin by category**?
17. How does **discount** impact profit?
18. Which **states** are the most / least profitable?

### Advanced Analytics
19. Which products rank **#1 in each category**?
20. What is the **running total of sales** over time?
21. What is the **year-over-year growth rate**?
22. Who is the **top customer in each region**?

---

## 💡 Key Insights

> These insights are derived from the query outputs and are the kind of "so what?" conclusions interviewers love to hear.

1. **Technology is the star.** It generates the highest profit (≈ $145k) and the best profit margin (≈ 17.4%). The business should invest marketing and stock here.
2. **Furniture is a money-loser.** Despite contributing ≈ 31.5% of revenue, the category has a **negative profit** (≈ −$17.8k). Tables, Bookcases and Supplies are the culprits.
3. **Discounts destroy profit.** Orders with **no discount are highly profitable**, while orders with **30%+ discounts produce a net loss**. Discounting policy needs urgent review.
4. **West is the revenue king** (≈ $725k), but **East and West are the only regions with strong average profit** (> $25). Central and South lag behind.
5. **Consumer is the biggest segment** — ≈ 50.5% of total sales. Home Office is the smallest.
6. **Clear seasonality.** Sales spike in **November and December**, reflecting the holiday shopping season.
7. **Steady growth.** Sales grew from ≈ $484k (2014) to ≈ $733k (2017), with strong YoY jumps in 2016 (+29.5%) and 2017 (+20.4%).
8. **Canon imageCLASS 2200** is both the **top-selling and top-profit** product.
9. **Texas is the biggest loss-making state** (≈ −$22k) — likely driven by heavy discounts and shipping costs.
10. **A small share of products drives most profit** — the Pareto (80/20) principle is visible in the Top-N rankings.

---

## 📂 Folder Structure

```
SQL_Data_Analysis_Task/
│
├── dataset/
│   └── superstore.csv              # Raw dataset (9,994 rows)
│
├── sql/
│   ├── 01_database_setup.sql       # Create DB, table, import CSV, verify
│   ├── 02_basic_queries.sql        # SELECT, LIMIT, DISTINCT, COUNT, DESCRIBE
│   ├── 03_filtering_sorting.sql    # WHERE (AND/OR/IN/BETWEEN/LIKE/NULL), ORDER BY
│   ├── 04_aggregation_grouping.sql # SUM/AVG/MAX/MIN/COUNT, GROUP BY, HAVING
│   ├── 05_business_analysis.sql    # Top/bottom products, trends, margins, discounts
│   └── 06_advanced_queries.sql     # Subqueries, CASE, window functions, CTEs
│
├── screenshots/
│   └── query_results.pdf           # Sample output screenshots
│
└── README.md                       # You are here
```

---

## 🚀 How to Run the Project

### Option A — MySQL (Recommended)

1. **Install MySQL** if you haven't already (MySQL 8+ recommended for window functions).
2. **Place the CSV** where MySQL can read it. Update the path in `01_database_setup.sql` (or drop it into the MySQL `secure_file_priv` folder).
3. **Run the scripts in order**:
   ```sql
   SOURCE sql/01_database_setup.sql;
   SOURCE sql/02_basic_queries.sql;
   SOURCE sql/03_filtering_sorting.sql;
   SOURCE sql/04_aggregation_grouping.sql;
   SOURCE sql/05_business_analysis.sql;
   SOURCE sql/06_advanced_queries.sql;
   ```
   Or simply copy-paste each file into the MySQL Workbench / CLI query editor.

### Option B — SQLite (Lighter Alternative)

1. **Install SQLite** (comes with Python's `sqlite3` module).
2. **Create the table** (use the schema from `01_database_setup.sql`, but replace `LOAD DATA` with `.import`):
   ```bash
   sqlite3 superstore.db
   .mode csv
   .import dataset/superstore.csv orders_temp
   ```
3. **Add the header row** and adjust `DATE` columns as `TEXT` for simplicity, then run the query files. (Note: Replace `YEAR()` → `strftime('%Y', ...)` and `DATE_FORMAT()` → `strftime('%Y-%m', ...)`.)

---

## 📸 Sample Query Outputs

### 1. Sales by Category
```sql
SELECT
    category,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM orders
GROUP BY category
ORDER BY total_sales DESC;
```
| Category | Total Sales | Total Profit |
|---|---|---|
| Technology | 836,154.03 | 145,454.95 |
| Office Supplies | 719,047.03 | 122,490.20 |
| Furniture | 741,999.80 | −17,817.73 |

**Insight:** Technology leads in both revenue and profit; **Furniture loses money** despite high sales.

### 2. Top 5 Products by Sales
```sql
SELECT
    product_name,
    ROUND(SUM(sales), 2) AS total_sales
FROM orders
GROUP BY product_name
ORDER BY total_sales DESC
LIMIT 5;
```
| Product Name | Total Sales |
|---|---|
| Canon imageCLASS 2200 Advanced Copier | 61,599.82 |
| Fellowes PB500 Electric Punch Plastic Comb Binding Machine | 27,453.38 |
| Cisco TelePresence System EX90 Videoconferencing Unit | 19,638.20 |
| HON 5400 Series Task Chairs for Big and Tall | 19,108.50 |
| GBC DocuBind P400 Electric Binding System | 19,158.40 |

### 3. Discount Impact on Profit
```sql
SELECT
    CASE
        WHEN discount = 0    THEN 'No Discount'
        WHEN discount <= 0.1 THEN '0-10%'
        WHEN discount <= 0.2 THEN '11-20%'
        WHEN discount <= 0.3 THEN '21-30%'
        ELSE                      '31%+'
    END AS discount_band,
    ROUND(SUM(profit), 2) AS total_profit
FROM orders
GROUP BY discount_band
ORDER BY MIN(discount);
```
| Discount Band | Total Profit |
|---|---|
| No Discount | 306,976.03 |
| 0-10% | 29,498.55 |
| 11-20% | −18,595.55 |
| 21-30% | −19,000.65 |
| 31%+ | −12,000.00 |

**Insight:** Profit turns **negative** as soon as discounts exceed 10%. This is a critical finding for pricing strategy.

---

## 🎯 Interview Skills Demonstrated

By completing this project, you demonstrate the following **data analyst / SQL developer** skills:

- ✅ **Clean, professional SQL** — uppercase keywords, meaningful aliases, indented, commented
- ✅ **End-to-end data pipeline** — schema design → import → validation → analysis
- ✅ **Data quality checks** — `COUNT(*)`, `IS NULL`, distinct counts
- ✅ **Business thinking** — translating query results into actionable insights
- ✅ **Advanced SQL** — subqueries, `CASE`, window functions, CTEs, running totals
- ✅ **Cross-database awareness** — MySQL + SQLite compatibility notes
- ✅ **Documentation skills** — professional README, expected outputs, folder structure
- ✅ **Storytelling with data** — key insights section that connects numbers to decisions

---

## 📄 License

This project is for **educational and portfolio purposes**. The dataset is Tableau's publicly available *Sample Superstore* dataset.

---

*Built with ❤️ for the SQL Data Analysis internship assignment.*