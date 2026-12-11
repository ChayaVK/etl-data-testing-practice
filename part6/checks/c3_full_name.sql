-- rule: C3 | transformation | Full names that don't follow the trim-and-join rule
SELECT s.customer_id, d.full_name
FROM src_customers s
JOIN dim_customer d ON d.customer_id = s.customer_id
WHERE d.full_name <> TRIM(s.first_name) || ' ' || TRIM(s.last_name);
