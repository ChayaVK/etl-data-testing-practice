-- rule: C5 | history | Versions whose date of birth differs from the source (SCD Type 1)
SELECT d.customer_key, d.customer_id, d.date_of_birth, s.date_of_birth
FROM dim_customer d
JOIN src_customers s ON s.customer_id = d.customer_id
WHERE d.date_of_birth <> s.date_of_birth;
