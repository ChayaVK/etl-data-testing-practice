-- rule: C4 | transformation | Latest city version that doesn't follow the UNKNOWN rule
SELECT s.customer_id, s.city AS source_city, d.city AS loaded_city
FROM src_customers s
JOIN dim_customer d ON d.customer_id = s.customer_id
WHERE d.valid_from = (SELECT MAX(valid_from) FROM dim_customer x
                      WHERE x.customer_id = s.customer_id)
  AND d.city IS NOT COALESCE(NULLIF(TRIM(s.city), ''), 'UNKNOWN');
