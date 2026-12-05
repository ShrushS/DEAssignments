-- Databricks notebook source
-- MAGIC %md
-- MAGIC ### SQL Assignment 4 — Gmail signup dates

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Create and populate the sample table

-- COMMAND ----------

CREATE TABLE email_signup (
    id INT,
    email_id STRING,
    signup_date DATE
)
USING DELTA;

-- COMMAND ----------

INSERT INTO email_signup (id, email_id, signup_date)
VALUES
    (1, 'Rajesh@Gmail.com', DATE '2022-02-01'),
    (2, 'Rakesh_gmail@rediffmail.com', DATE '2023-01-22'),
    (3, 'Hitest@Gmail.com', DATE '2020-09-08'),
    (4, 'Salil@Gmmail.com', DATE '2019-07-05'),
    (5, 'Himanshu@Yahoo.com', DATE '2023-05-09'),
    (6, 'Hitesh@Twitter.com', DATE '2015-01-01'),
    (7, 'Rakesh@facebook.com', NULL);

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Summarize Gmail signups

-- COMMAND ----------

SELECT
    COUNT(*) AS count_gmail_account,
    MAX(signup_date) AS latest_signup_date,
    MIN(signup_date) AS first_signup_date,
    DATEDIFF(MAX(signup_date), MIN(signup_date)) AS diff_in_days
FROM email_signup
WHERE email_id ILIKE '%@gmail.com';

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Display a replacement for missing dates

-- COMMAND ----------

SELECT
    id,
    email_id,
    COALESCE(signup_date, DATE '1970-01-01') AS signup_date
FROM email_signup
ORDER BY id;