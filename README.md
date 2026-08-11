# SQL Data Analysis – Superstore Sales

## Project Overview

This project demonstrates SQL for data analysis using the Superstore Sales dataset. The analysis focuses on data exploration, filtering, sorting, aggregation, grouping, and business insights using MySQL. It is designed to showcase practical SQL skills commonly required for data analyst roles.

## Dataset

The dataset contains retail sales transactions, including:

* Orders
* Customers
* Products
* Sales
* Profit
* Discounts
* Regions
* Categories
* Segments

## SQL Concepts Used

* SELECT statements
* WHERE filtering
* ORDER BY sorting
* GROUP BY aggregation
* HAVING clause
* Aggregate functions (SUM, AVG, COUNT, MIN, MAX)
* CASE statements
* Subqueries
* Common Table Expressions (CTEs)
* Window functions

## Project Structure

SQL-Data-Analysis-Superstore/

* dataset/

  * superstore.csv
* sql/

  * 01_database_setup.sql
  * 02_basic_queries.sql
  * 03_filtering_sorting.sql
  * 04_aggregation_grouping.sql
  * 05_business_analysis.sql
  * 06_advanced_queries.sql
* screenshots/

  * query_results.pdf
* README.md

## Business Questions Answered

* What is the total sales and profit?
* Which category generates the highest sales?
* Which region is the most profitable?
* Which products generate the highest revenue?
* How do discounts affect profit?
* Which customer segment contributes the most sales?

## Sample SQL Query

```sql
SELECT Category,
       SUM(Sales) AS Total_Sales,
       SUM(Profit) AS Total_Profit
FROM orders
GROUP BY Category
ORDER BY Total_Sales DESC;
```

## Key Insights

* Technology generates the highest profit.
* The West region contributes the highest revenue.
* Consumer is the largest customer segment.
* Higher discounts generally reduce profitability.

## How to Run

1. Create a MySQL database.
2. Execute `01_database_setup.sql`.
3. Import `dataset/superstore.csv`.
4. Run the remaining SQL scripts in order.
5. Review the query outputs and business insights.

## Tools Used

* MySQL
* SQL
* DB Browser for SQLite (optional)
* MySQL Workbench

## Author

**Harsh Tyagi**

This project was completed as part of a SQL Data Analysis assignment to demonstrate practical database querying and business analysis skills.
