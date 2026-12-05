-- Databricks notebook source
-- MAGIC %md
-- MAGIC ### SQL Assignment 5 — Sales window functions

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Create and populate the sample table

-- COMMAND ----------

CREATE TABLE sales_data (
    productid INT,
    sale_date DATE,
    quantity_sold INT
)
USING DELTA;

-- COMMAND ----------

INSERT INTO sales_data (productid, sale_date, quantity_sold)
VALUES
    (1, DATE '2022-01-01', 20),
    (2, DATE '2022-01-01', 15),
    (1, DATE '2022-01-02', 10),
    (2, DATE '2022-01-02', 25),
    (1, DATE '2022-01-03', 30),
    (2, DATE '2022-01-03', 18),
    (1, DATE '2022-01-04', 12),
    (2, DATE '2022-01-04', 22);

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Find the latest sale for each product

-- COMMAND ----------

WITH ranked_sales AS (
    SELECT
        productid,
        sale_date,
        quantity_sold,
        RANK() OVER (PARTITION BY productid ORDER BY sale_date DESC) AS sale_rank
    FROM sales_data
)
SELECT productid, sale_date, quantity_sold, sale_rank
FROM ranked_sales
WHERE sale_rank = 1
ORDER BY productid, sale_date;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Compare each quantity with the previous sale

-- COMMAND ----------

WITH previous_sales AS (
    SELECT
        productid,
        sale_date,
        quantity_sold,
        LAG(quantity_sold) OVER (PARTITION BY productid ORDER BY sale_date) AS previous_quantity
    FROM sales_data
)
SELECT
    productid,
    sale_date,
    quantity_sold,
    previous_quantity,
    quantity_sold - previous_quantity AS quantity_difference
FROM previous_sales
ORDER BY productid, sale_date;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Return the first and last quantities

-- COMMAND ----------

SELECT
    productid,
    sale_date,
    quantity_sold,
    FIRST_VALUE(quantity_sold) OVER product_timeline AS first_quantity,
    LAST_VALUE(quantity_sold) OVER product_timeline AS last_quantity
FROM sales_data
WINDOW product_timeline AS (
    PARTITION BY productid
    ORDER BY sale_date
    ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
)
ORDER BY productid, sale_date;