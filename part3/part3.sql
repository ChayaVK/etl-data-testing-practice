-- QAMadeEasy ETL & Data Testing: every query from Part 3
-- Run one query at a time: select its lines, then press Ctrl + Enter in DB Browser for SQLite.

-- [structure] Which columns does dim_customer have?
SELECT name AS column_name, type AS data_type
FROM pragma_table_info('dim_customer');

-- [rule_cases] Which C4 cases are in the source data?
SELECT customer_id,
       '[' || IFNULL(city, 'NULL') || ']' AS source_city,
       CASE WHEN city IS NULL THEN 'NULL value'
            WHEN TRIM(city) = '' THEN 'blank text'
            ELSE 'normal value' END AS case_covered
FROM src_customers
WHERE customer_id IN (101, 108, 113);
