SELECT name AS column_name, type AS data_type
FROM pragma_table_info('dim_customer');
SELECT customer_id,
       '[' || IFNULL(city, 'NULL') || ']' AS source_city,
       CASE WHEN city IS NULL THEN 'NULL value'
            WHEN TRIM(city) = '' THEN 'blank text'
            ELSE 'normal value' END AS case_covered
FROM src_customers
WHERE customer_id IN (101, 108, 113);
