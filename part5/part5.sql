SELECT 'Completeness' AS dimension, 'customers with a known city' AS measure,
       ROUND(100.0 * SUM(city IS NOT NULL AND TRIM(city) NOT IN ('', 'UNKNOWN'))
             / COUNT(*), 1) AS score_pct
FROM dim_customer WHERE is_current = 1
UNION ALL
SELECT 'Uniqueness', 'transactions loaded once',
       ROUND(100.0 * COUNT(DISTINCT txn_id) / COUNT(*), 1)
FROM fact_transaction
UNION ALL
SELECT 'Validity', 'emails in a valid format',
       ROUND(100.0 * SUM(email LIKE '%_@_%._%') / COUNT(*), 1)
FROM src_customers
UNION ALL
SELECT 'Integrity', 'transactions with an account',
       ROUND(100.0 * SUM(account_key IS NOT NULL) / COUNT(*), 1)
FROM fact_transaction
UNION ALL
SELECT 'Consistency', 'customers with one current row',
       ROUND(100.0 * SUM(n = 1) / COUNT(*), 1)
FROM (SELECT customer_id, SUM(is_current) AS n
      FROM dim_customer GROUP BY customer_id);
SELECT COUNT(*)                 AS rows,
       SUM(amount IS NULL)      AS nulls,
       COUNT(DISTINCT amount)   AS distinct_values,
       MIN(amount)              AS min_value,
       MAX(amount)              AS max_value,
       ROUND(AVG(amount), 2)    AS average
FROM src_transactions
WHERE currency = 'INR';
SELECT channel, COUNT(*) AS rows,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM src_transactions), 1) AS pct
FROM src_transactions
GROUP BY channel
ORDER BY rows DESC;
SELECT status, COUNT(*) AS rows
FROM src_transactions
GROUP BY status
ORDER BY rows DESC;
WITH s AS (
  SELECT t.txn_date, COUNT(*) AS src_rows,
         ROUND(SUM(CASE WHEN t.currency = 'USD' THEN t.amount * r.rate_to_inr
                        ELSE t.amount END), 2) AS src_inr
  FROM src_transactions t
  LEFT JOIN src_fx_rates r ON r.rate_date = t.txn_date AND r.currency = t.currency
  WHERE UPPER(t.status) <> 'CANCELLED'
  GROUP BY t.txn_date
), w AS (
  SELECT txn_date, COUNT(*) AS dw_rows, ROUND(SUM(amount_inr), 2) AS dw_inr
  FROM fact_transaction GROUP BY txn_date
)
SELECT s.txn_date, s.src_rows, w.dw_rows, s.src_inr, w.dw_inr,
       ROUND(w.dw_inr - s.src_inr, 2) AS difference,
       CASE WHEN s.src_rows = w.dw_rows AND ROUND(w.dw_inr - s.src_inr, 2) = 0
            THEN 'MATCH' ELSE 'CHECK' END AS result
FROM s JOIN w ON w.txn_date = s.txn_date
ORDER BY s.txn_date;
SELECT channel,
       COUNT(*)                AS transactions,
       ROUND(SUM(amount_inr), 2) AS total_inr
FROM fact_transaction
WHERE txn_date BETWEEN '2026-12-01' AND '2026-12-10'
GROUP BY channel
ORDER BY channel;
SELECT channel,
       COUNT(*)                AS transactions,
       ROUND(SUM(amount_inr), 2) AS total_inr
FROM fact_transaction
WHERE txn_date >= '2026-12-01' AND txn_date < '2026-12-10'
GROUP BY channel
ORDER BY channel;
SELECT MAX(loaded_at) AS last_load,
       MAX(txn_date)  AS latest_txn_date,
       ROUND((julianday('2026-12-11 08:00:00') - julianday(MAX(loaded_at))) * 24, 1)
                      AS hours_since_load
FROM fact_transaction;
WITH daily AS (
  SELECT txn_date, COUNT(*) AS n FROM fact_transaction GROUP BY txn_date
)
SELECT d.txn_date, d.n AS rows_loaded,
       ROUND(a.avg_n, 1) AS avg_last_7_days,
       CASE WHEN d.n < 0.8 * a.avg_n THEN 'ALERT' ELSE 'ok' END AS status
FROM daily d
JOIN (SELECT d2.txn_date, AVG(p.n) AS avg_n
      FROM daily d2
      JOIN daily p ON p.txn_date <  d2.txn_date
                  AND p.txn_date >= date(d2.txn_date, '-7 day')
      GROUP BY d2.txn_date) a ON a.txn_date = d.txn_date
WHERE d.txn_date >= '2026-12-08'
ORDER BY d.txn_date;
