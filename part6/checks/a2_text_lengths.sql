-- rule: A2 | completeness | Account text values cut short or changed in length
SELECT s.account_id, s.branch, d.branch
FROM src_accounts s
JOIN dim_account d ON d.account_id = s.account_id
WHERE LENGTH(d.branch) <> LENGTH(s.branch)
   OR LENGTH(d.account_type) <> LENGTH(s.account_type);
