-- rule: C6 | history | Older versions that were never closed
SELECT old.customer_key, old.customer_id, old.city, old.valid_to, old.is_current
FROM dim_customer old
JOIN dim_customer newer ON newer.customer_id = old.customer_id
                       AND newer.valid_from > old.valid_from
WHERE old.valid_to IS NULL OR old.is_current = 1;
