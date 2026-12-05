-- Databricks notebook source
-- MAGIC %md
-- MAGIC ### SQL Assignment 3 — Department salary totals

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Create and populate the sample table

-- COMMAND ----------

CREATE TABLE dept_tbl (
    id_deptname STRING,
    emp_name STRING,
    salary INT
)
USING DELTA;

-- COMMAND ----------

INSERT INTO dept_tbl (id_deptname, emp_name, salary)
VALUES
    ('1111-MATH', 'RAHUL', 10000),
    ('1111-MATH', 'RAKESH', 20000),
    ('2222-SCIENCE', 'AKASH', 10000),
    ('222-SCIENCE', 'ANDREW', 10000),
    ('22-CHEM', 'ANKIT', 25000),
    ('3333-CHEM', 'SONIKA', 12000),
    ('4444-BIO', 'HITESH', 2300),
    ('44-BIO', 'AKSHAY', 10000);

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Calculate total salary by department

-- COMMAND ----------

WITH employee_departments AS (
    SELECT SPLIT(id_deptname, '-')[1] AS dept_name, salary
    FROM dept_tbl
)
SELECT dept_name, SUM(salary) AS total_salary
FROM employee_departments
GROUP BY dept_name
ORDER BY dept_name;