-- QAMadeEasy ETL & Data Testing: every query from Part 2
-- Run one query at a time: select its lines, then press Ctrl + Enter in DB Browser for SQLite.

-- [tables] Which tables are in the database?
SELECT name FROM sqlite_master WHERE type = 'table' ORDER BY name;

-- [peek] A first look at the customers
SELECT customer_id, first_name, last_name, city, date_of_birth
FROM src_customers
LIMIT 5;

-- [where] Customers in Pune
SELECT customer_id, first_name, last_name, city
FROM src_customers
WHERE city = 'Pune';

-- [order] The five biggest amounts over 10,000
SELECT txn_id, account_id, amount, currency
FROM src_transactions
WHERE amount > 10000
ORDER BY amount DESC
LIMIT 5;

-- [distinct] Which currencies appear?
SELECT DISTINCT currency FROM src_transactions;

-- [nulls] Customers with no city
SELECT customer_id, first_name, city
FROM src_customers
WHERE city IS NULL OR TRIM(city) = '';

-- [in_between] Cancelled transactions in the first ten days
SELECT txn_id, txn_date, status
FROM src_transactions
WHERE status IN ('CANCELLED', 'Cancelled')
  AND txn_date BETWEEN '2026-12-01' AND '2026-12-10';

-- [like] Emails with a bad format
SELECT customer_id, email
FROM src_customers
WHERE email NOT LIKE '%_@_%._%';

-- [count] Count rows, values and distinct values
SELECT COUNT(*)             AS total_rows,
       COUNT(city)          AS rows_with_city,
       COUNT(DISTINCT city) AS distinct_cities
FROM src_customers;

-- [group] Totals per currency
SELECT currency,
       COUNT(*)              AS txns,
       ROUND(SUM(amount), 2) AS total_amount,
       MIN(amount)           AS smallest,
       MAX(amount)           AS largest
FROM src_transactions
GROUP BY currency;

-- [by_day] Transactions per day
SELECT txn_date, COUNT(*) AS txns
FROM src_transactions
GROUP BY txn_date
ORDER BY txn_date;

-- [having] Accounts with 7 or more transactions
SELECT account_id, COUNT(*) AS txns
FROM src_transactions
GROUP BY account_id
HAVING COUNT(*) >= 7
ORDER BY txns DESC, account_id;

-- [dup_email] Is any email used twice?
SELECT email, COUNT(*) AS times
FROM src_customers
GROUP BY email
HAVING COUNT(*) > 1;

-- [inner_join] Customers in Chennai and their accounts
SELECT c.customer_id, c.first_name, a.account_id, a.account_type
FROM src_customers c
JOIN src_accounts a ON a.customer_id = c.customer_id
WHERE c.city = 'Chennai';

-- [left_join] Accounts that have no transactions
SELECT a.account_id, a.status
FROM src_accounts a
LEFT JOIN src_transactions t ON t.account_id = a.account_id
WHERE t.txn_id IS NULL;

-- [three_join] Each transaction with its customer's name
SELECT t.txn_id, t.txn_date, c.first_name, a.account_type, t.amount
FROM src_transactions t
JOIN src_accounts a  ON a.account_id = t.account_id
JOIN src_customers c ON c.customer_id = a.customer_id
ORDER BY t.txn_id
LIMIT 5;

-- [except] Accounts that appear in no transaction
SELECT account_id FROM src_accounts
EXCEPT
SELECT account_id FROM src_transactions;

-- [intersect] Customers who have both a savings and a current account
SELECT customer_id FROM src_accounts WHERE account_type = 'SAVINGS'
INTERSECT
SELECT customer_id FROM src_accounts WHERE account_type = 'CURRENT';

-- [union] Row counts of three tables in one result
SELECT 'customers' AS table_name, COUNT(*) AS row_count FROM src_customers
UNION ALL
SELECT 'accounts', COUNT(*) FROM src_accounts
UNION ALL
SELECT 'transactions', COUNT(*) FROM src_transactions;

-- [sub_in] Transactions on closed accounts
SELECT txn_id, account_id, txn_date, amount
FROM src_transactions
WHERE account_id IN (SELECT account_id
                     FROM src_accounts
                     WHERE status = 'CLOSED')
ORDER BY txn_id;

-- [cte] The expected INR amount for USD transactions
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

-- [rownum] Number the transactions of account 5003
SELECT txn_id, txn_date, amount,
       ROW_NUMBER() OVER (ORDER BY txn_date, txn_id) AS n
FROM src_transactions
WHERE account_id = 5003;

-- [running] Net movement on account 5003, one transaction at a time
SELECT txn_id, txn_date, txn_type, amount,
       SUM(CASE WHEN txn_type = 'CREDIT' THEN amount ELSE -amount END)
         OVER (ORDER BY txn_date, txn_id) AS net_movement
FROM src_transactions
WHERE account_id = 5003 AND currency = 'INR' AND status = 'SUCCESS';

-- [latest] The latest transaction of each account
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

-- [case] Put each amount into a band
SELECT txn_id, amount,
       CASE WHEN amount >= 10000 THEN 'HIGH'
            WHEN amount >= 1000  THEN 'MEDIUM'
            ELSE 'LOW' END AS band
FROM src_transactions
WHERE currency = 'INR'
ORDER BY txn_id
LIMIT 6;

-- [trim] Last names with extra spaces
SELECT customer_id,
       '[' || last_name || ']'       AS stored_value,
       '[' || TRIM(last_name) || ']' AS trimmed,
       LENGTH(last_name)             AS length
FROM src_customers
WHERE last_name <> TRIM(last_name);

-- [coalesce] The city rule, written in SQL
SELECT customer_id, city,
       COALESCE(NULLIF(TRIM(city), ''), 'UNKNOWN') AS city_after_rule
FROM src_customers
WHERE customer_id IN (101, 108, 113);

-- [dates] Month, next day and weekday
SELECT txn_date,
       strftime('%Y-%m', txn_date) AS month,
       date(txn_date, '+1 day')     AS next_day,
       strftime('%w', txn_date)     AS weekday_no
FROM src_transactions
GROUP BY txn_date
ORDER BY txn_date
LIMIT 3;
