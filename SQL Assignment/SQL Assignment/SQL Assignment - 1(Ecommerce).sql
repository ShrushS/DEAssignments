-- Databricks notebook source
-- MAGIC %md
-- MAGIC ### SQL Assignment 1 — Ecommerce

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Question 1 — Create the ecommerce schema
-- MAGIC
-- MAGIC Create and select the schema in the same catalog.

-- COMMAND ----------

CREATE SCHEMA IF NOT EXISTS workspace.ecommerce;

-- COMMAND ----------

USE SCHEMA ecommerce;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Question 2 — Create four tables
-- MAGIC
-- MAGIC Define the final column types up front. 

-- COMMAND ----------

CREATE TABLE gold_member_users (
    user_id STRING,
    signup_date DATE
)
USING DELTA;

-- COMMAND ----------

CREATE TABLE users (
    userid STRING,
    signup_date DATE
)
USING DELTA
TBLPROPERTIES ('delta.feature.catalogManaged' = 'supported');

-- COMMAND ----------

CREATE TABLE sales (
    userid STRING,
    created_date DATE,
    product_id INT
)
USING DELTA;

-- COMMAND ----------

CREATE TABLE product (
    product_id INT,
    product_name STRING,
    price INT
)
USING DELTA;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Question 3 — Load the sample data

-- COMMAND ----------

INSERT INTO gold_member_users
VALUES
    ('John', DATE '2017-09-22'),
    ('Mary', DATE '2017-04-21');

-- COMMAND ----------

INSERT INTO users
VALUES
    ('John', DATE '2014-09-02'),
    ('Michel', DATE '2015-01-15'),
    ('Mary', DATE '2014-04-11');

-- COMMAND ----------

INSERT INTO sales
VALUES
    ('John', DATE '2017-04-19', 2),
    ('Mary', DATE '2019-12-18', 1),
    ('Michel', DATE '2020-07-20', 3),
    ('John', DATE '2019-10-23', 2),
    ('John', DATE '2018-03-19', 3),
    ('Mary', DATE '2016-12-20', 2),
    ('John', DATE '2016-11-09', 1),
    ('John', DATE '2016-05-20', 3),
    ('Michel', DATE '2017-09-24', 1),
    ('John', DATE '2017-03-11', 2),
    ('John', DATE '2016-03-11', 1),
    ('Mary', DATE '2016-11-10', 1),
    ('Mary', DATE '2017-12-07', 2);

-- COMMAND ----------

INSERT INTO product
VALUES
    (1, 'Mobile', 980),
    (2, 'Ipad', 870),
    (3, 'Laptop', 330);

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Question 4 — List the tables

-- COMMAND ----------

SHOW TABLES IN ecommerce;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Question 5 — Count all records
-- MAGIC
-- MAGIC Return all four counts in one query.

-- COMMAND ----------

SELECT
    (SELECT COUNT(*) FROM gold_member_users) AS gold_member_count,
    (SELECT COUNT(*) FROM users) AS users_count,
    (SELECT COUNT(*) FROM sales) AS sales_count,
    (SELECT COUNT(*) FROM product) AS product_count;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Question 6 — Total spending by customer

-- COMMAND ----------

SELECT
    s.userid AS customer_name,
    SUM(p.price) AS total_amount
FROM sales AS s
INNER JOIN product AS p ON s.product_id = p.product_id
GROUP BY s.userid
ORDER BY total_amount DESC, customer_name;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Question 7 — Distinct visit dates
-- MAGIC
-- MAGIC

-- COMMAND ----------

SELECT DISTINCT
    created_date AS date,
    userid AS customer_name
FROM sales
ORDER BY customer_name, date;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Question 8 — First purchase by customer

-- COMMAND ----------

WITH ranked_sales AS (
    SELECT
        u.userid AS customer_name,
        s.created_date,
        p.product_name,
        ROW_NUMBER() OVER (
            PARTITION BY u.userid
            ORDER BY s.created_date, s.product_id
        ) AS purchase_number
    FROM users AS u
    INNER JOIN sales AS s ON u.userid = s.userid
    INNER JOIN product AS p ON s.product_id = p.product_id
)
SELECT customer_name, created_date, product_name
FROM ranked_sales
WHERE purchase_number = 1
ORDER BY customer_name;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Question 9 — Most purchased items

-- COMMAND ----------

WITH purchase_counts AS (
    SELECT userid, product_id, COUNT(*) AS item_count
    FROM sales
    GROUP BY userid, product_id
),
ranked_purchases AS (
    SELECT
        userid,
        product_id,
        item_count,
        DENSE_RANK() OVER (PARTITION BY userid ORDER BY item_count DESC) AS purchase_rank
    FROM purchase_counts
)
SELECT userid AS customer_name, item_count
FROM ranked_purchases
WHERE purchase_rank = 1
ORDER BY customer_name, product_id;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Question 10 — Customers without gold membership

-- COMMAND ----------

SELECT u.userid AS customer_name
FROM users AS u
LEFT ANTI JOIN gold_member_users AS g ON u.userid = g.user_id
ORDER BY customer_name;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Question 11 — Spending during gold membership

-- COMMAND ----------

SELECT
    s.userid AS customer_name,
    SUM(p.price) AS total_amount
FROM sales AS s
INNER JOIN gold_member_users AS g
    ON s.userid = g.user_id AND s.created_date >= g.signup_date
INNER JOIN product AS p ON s.product_id = p.product_id
GROUP BY s.userid
ORDER BY customer_name;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Question 12 — Customer names beginning with M

-- COMMAND ----------

SELECT userid AS customer_name
FROM users
WHERE userid LIKE 'M%'
ORDER BY customer_name;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Question 13 — Distinct customer identifiers

-- COMMAND ----------

SELECT DISTINCT userid
FROM users
ORDER BY userid;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Question 14 — Rename the product price column

-- COMMAND ----------

ALTER TABLE product
SET TBLPROPERTIES (
    'delta.columnMapping.mode' = 'name'
);

-- COMMAND ----------

ALTER TABLE product
RENAME COLUMN price TO price_value;

-- COMMAND ----------

SELECT product_id, product_name, price_value
FROM product
ORDER BY product_id;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Question 15 — Rename Ipad to Iphone

-- COMMAND ----------

UPDATE product
SET product_name = 'Iphone'
WHERE product_name = 'Ipad';

-- COMMAND ----------

SELECT product_id, product_name, price_value
FROM product
ORDER BY product_id;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Question 16 — Rename the gold membership table

-- COMMAND ----------

ALTER TABLE gold_member_users RENAME TO gold_membership_users;

-- COMMAND ----------

SELECT user_id, signup_date
FROM gold_membership_users
ORDER BY user_id;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Question 17 — Add gold membership status

-- COMMAND ----------

ALTER TABLE gold_membership_users ADD COLUMNS (Status STRING);

-- COMMAND ----------

UPDATE gold_membership_users
SET Status = CASE WHEN signup_date IS NOT NULL THEN 'Yes' ELSE 'No' END;

-- COMMAND ----------

SELECT user_id, signup_date, Status
FROM gold_membership_users
ORDER BY user_id;

-- COMMAND ----------

SELECT
    u.userid AS customer_name,
    COALESCE(g.Status, 'No') AS Status
FROM users AS u
LEFT JOIN gold_membership_users AS g ON u.userid = g.user_id
ORDER BY customer_name;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Question 18 — Delete two users and roll back

-- COMMAND ----------

DECLARE OR REPLACE VARIABLE users_before_delete TIMESTAMP
DEFAULT CURRENT_TIMESTAMP();

-- COMMAND ----------

DELETE FROM users WHERE userid = 'John';

-- COMMAND ----------

SELECT userid, signup_date
FROM users
ORDER BY userid;

-- COMMAND ----------

DELETE FROM users WHERE userid = 'Mary';

-- COMMAND ----------

SELECT userid, signup_date
FROM users
ORDER BY userid;

-- COMMAND ----------

RESTORE TABLE workspace.ecommerce.users TO TIMESTAMP AS OF '2026-12-05 08:49:35.371';

-- COMMAND ----------

SELECT userid, signup_date
FROM users
ORDER BY userid;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Question 19 — Insert a duplicate laptop

-- COMMAND ----------

INSERT INTO product (product_id, product_name, price_value)
VALUES (3, 'Laptop', 330);

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Question 20 — Find duplicate product rows

-- COMMAND ----------

SELECT
    product_id,
    product_name,
    price_value,
    COUNT(*) AS duplicate_count
FROM product
GROUP BY product_id, product_name, price_value
HAVING COUNT(*) > 1
ORDER BY product_id, product_name, price_value;