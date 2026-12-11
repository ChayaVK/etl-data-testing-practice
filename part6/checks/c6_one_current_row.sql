-- rule: C6 | history | Customers without exactly one current row
SELECT customer_id, SUM(is_current) AS current_rows
FROM dim_customer
GROUP BY customer_id
HAVING SUM(is_current) <> 1;
