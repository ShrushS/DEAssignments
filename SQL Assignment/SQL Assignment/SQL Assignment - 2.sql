-- Databricks notebook source
-- MAGIC %md
-- MAGIC ### SQL Assignment 2 — Products sold by date

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Create and populate the sample table

-- COMMAND ----------

CREATE TABLE product_details (
    sell_date DATE,
    product STRING
)
USING DELTA;

-- COMMAND ----------

INSERT INTO product_details (sell_date, product)
VALUES
    (DATE '2020-05-30', 'Headphones'),
    (DATE '2020-06-01', 'Pencil'),
    (DATE '2020-06-02', 'Mask'),
    (DATE '2020-05-30', 'Basketball'),
    (DATE '2020-06-01', 'Book'),
    (DATE '2020-06-02', ' Mask '),
    (DATE '2020-05-30', 'T-Shirt');

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Count and list distinct products by date

-- COMMAND ----------

WITH cleaned_products AS (
    SELECT sell_date, TRIM(product) AS product
    FROM product_details
)
SELECT
    sell_date,
    COUNT(DISTINCT product) AS product_count,
    CONCAT_WS(', ', SORT_ARRAY(COLLECT_SET(product))) AS product
FROM cleaned_products
GROUP BY sell_date
ORDER BY sell_date;