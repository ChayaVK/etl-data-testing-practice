-- rule: A2 | completeness | Source accounts missing from dim_account
SELECT s.account_id, s.status
FROM src_accounts s
LEFT JOIN dim_account d ON d.account_id = s.account_id
WHERE d.account_id IS NULL;
