-- rule: F5 | transformation | Amounts that don't match the expected INR value
SELECT t.txn_id, t.currency, t.amount, f.amount_inr
FROM src_transactions t
JOIN fact_transaction f ON f.txn_id = t.txn_id
LEFT JOIN src_fx_rates r ON r.rate_date = t.txn_date AND r.currency = t.currency
WHERE f.amount_inr <> CASE WHEN t.currency = 'USD'
                           THEN ROUND(t.amount * r.rate_to_inr, 2)
                           ELSE t.amount END;
