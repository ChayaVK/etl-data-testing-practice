SELECT name FROM sqlite_master WHERE type = 'table' ORDER BY name;
SELECT customer_id, first_name, last_name, city, date_of_birth
FROM src_customers
LIMIT 5;
SELECT customer_id, first_name, last_name, city
FROM src_customers
WHERE city = 'Pune';
SELECT txn_id, account_id, amount, currency
FROM src_transactions
WHERE amount > 10000
ORDER BY amount DESC
LIMIT 5;
SELECT DISTINCT currency FROM src_transactions;
SELECT customer_id, first_name, city
FROM src_customers
WHERE city IS NULL OR TRIM(city) = '';
SELECT txn_id, txn_date, status
FROM src_transactions
WHERE status IN ('CANCELLED', 'Cancelled')
  AND txn_date BETWEEN '2026-12-01' AND '2026-12-10';
SELECT customer_id, email
FROM src_customers
WHERE email NOT LIKE '%_@_%._%';
SELECT COUNT(*)             AS total_rows,
       COUNT(city)          AS rows_with_city,
       COUNT(DISTINCT city) AS distinct_cities
FROM src_customers;
SELECT currency,
       COUNT(*)              AS txns,
       ROUND(SUM(amount), 2) AS total_amount,
       MIN(amount)           AS smallest,
       MAX(amount)           AS largest
FROM src_transactions
GROUP BY currency;
SELECT txn_date, COUNT(*) AS txns
FROM src_transactions
GROUP BY txn_date
ORDER BY txn_date;
SELECT account_id, COUNT(*) AS txns
FROM src_transactions
GROUP BY account_id
HAVING COUNT(*) >= 7
ORDER BY txns DESC;
SELECT email, COUNT(*) AS times
FROM src_customers
GROUP BY email
HAVING COUNT(*) > 1;
SELECT c.customer_id, c.first_name, a.account_id, a.account_type
FROM src_customers c
JOIN src_accounts a ON a.customer_id = c.customer_id
WHERE c.city = 'Chennai';
SELECT a.account_id, a.status
FROM src_accounts a
LEFT JOIN src_transactions t ON t.account_id = a.account_id
WHERE t.txn_id IS NULL;
SELECT t.txn_id, t.txn_date, c.first_name, a.account_type, t.amount
FROM src_transactions t
JOIN src_accounts a  ON a.account_id = t.account_id
JOIN src_customers c ON c.customer_id = a.customer_id
ORDER BY t.txn_id
LIMIT 5;
SELECT account_id FROM src_accounts
EXCEPT
SELECT account_id FROM src_transactions;
SELECT customer_id FROM src_accounts WHERE account_type = 'SAVINGS'
INTERSECT
SELECT customer_id FROM src_accounts WHERE account_type = 'CURRENT';
SELECT 'customers' AS table_name, COUNT(*) AS row_count FROM src_customers
UNION ALL
SELECT 'accounts', COUNT(*) FROM src_accounts
UNION ALL
SELECT 'transactions', COUNT(*) FROM src_transactions;
SELECT txn_id, account_id, txn_date, amount
FROM src_transactions
WHERE account_id IN (SELECT account_id
                     FROM src_accounts
                     WHERE status = 'CLOSED')
ORDER BY txn_id;
WITH usd AS (
  SELECT t.txn_id, t.txn_date, t.amount, r.rate_to_inr
  FROM src_transactions t
  JOIN src_fx_rates r ON r.rate_date = t.txn_date AND r.currency = t.currency
)
SELECT txn_id, txn_date, amount, rate_to_inr,
       ROUND(amount * rate_to_inr, 2) AS expected_inr
FROM usd
ORDER BY txn_id
LIMIT 5;
SELECT txn_id, txn_date, amount,
       ROW_NUMBER() OVER (ORDER BY txn_date, txn_id) AS n
FROM src_transactions
WHERE account_id = 5003;
SELECT txn_id, txn_date, txn_type, amount,
       SUM(CASE WHEN txn_type = 'CREDIT' THEN amount ELSE -amount END)
         OVER (ORDER BY txn_date, txn_id) AS net_movement
FROM src_transactions
WHERE account_id = 5003 AND currency = 'INR' AND status = 'SUCCESS';
WITH ranked AS (
  SELECT account_id, txn_id, txn_date, amount,
         ROW_NUMBER() OVER (PARTITION BY account_id
                            ORDER BY txn_date DESC, txn_id DESC) AS rn
  FROM src_transactions
)
SELECT account_id, txn_id, txn_date, amount
FROM ranked
WHERE rn = 1
ORDER BY account_id
LIMIT 6;
SELECT txn_id, amount,
       CASE WHEN amount >= 10000 THEN 'HIGH'
            WHEN amount >= 1000  THEN 'MEDIUM'
            ELSE 'LOW' END AS band
FROM src_transactions
WHERE currency = 'INR'
ORDER BY txn_id
LIMIT 6;
SELECT customer_id,
       '[' || last_name || ']'       AS stored_value,
       '[' || TRIM(last_name) || ']' AS trimmed,
       LENGTH(last_name)             AS length
FROM src_customers
WHERE last_name <> TRIM(last_name);
SELECT customer_id, city,
       COALESCE(NULLIF(TRIM(city), ''), 'UNKNOWN') AS city_after_rule
FROM src_customers
WHERE customer_id IN (101, 108, 113);
SELECT txn_date,
       strftime('%Y-%m', txn_date) AS month,
       date(txn_date, '+1 day')     AS next_day,
       strftime('%w', txn_date)     AS weekday_no
FROM src_transactions
GROUP BY txn_date
ORDER BY txn_date
LIMIT 3;
