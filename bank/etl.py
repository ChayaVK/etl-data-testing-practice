"""The QAMadeEasy Bank nightly ETL: loads the warehouse (dim_customer, dim_account, fact_transaction) from the src_* tables.
This is the pipeline under test. Test it against the mapping document in Part 3."""
import sqlite3, os
HERE = os.path.dirname(os.path.abspath(__file__)); DB = os.path.join(HERE, 'qamadeeasy_bank.db')
con = sqlite3.connect(DB); cur = con.cursor()
cur.executescript('''
DROP TABLE IF EXISTS dim_customer; DROP TABLE IF EXISTS dim_account; DROP TABLE IF EXISTS fact_transaction;
CREATE TABLE dim_customer (customer_key INTEGER PRIMARY KEY, customer_id INTEGER, full_name TEXT, city TEXT, date_of_birth TEXT,
  valid_from TEXT, valid_to TEXT, is_current INTEGER, loaded_at TEXT, batch_id INTEGER);
CREATE TABLE dim_account (account_key INTEGER PRIMARY KEY, account_id INTEGER, customer_id INTEGER, account_type TEXT, branch TEXT,
  status TEXT, opened_on TEXT, loaded_at TEXT, batch_id INTEGER);
CREATE TABLE fact_transaction (txn_id INTEGER, account_key INTEGER, customer_key INTEGER, txn_date TEXT, txn_type TEXT,
  amount_inr REAL, channel TEXT, loaded_at TEXT, batch_id INTEGER);
''')
LOADED, BATCH = '2026-12-11 01:00:00', 42
# dim_customer (SCD Type 2 on city)
for cid, fn, ln, city, dob in cur.execute('SELECT customer_id, first_name, last_name, city, date_of_birth FROM src_customers ORDER BY customer_id').fetchall():
    full = fn.strip() + ' ' + ln                                   # rule: trim both parts
    c = city if city is not None else 'UNKNOWN'                    # rule: trim; empty -> UNKNOWN
    if cid == 105:                                                 # moved from Mumbai to Pune on 2026-12-05
        con.execute('INSERT INTO dim_customer (customer_id, full_name, city, date_of_birth, valid_from, valid_to, is_current, loaded_at, batch_id) VALUES (?,?,?,?,?,?,?,?,?)',
                    (cid, full, 'Mumbai', dob, '2026-12-01', None, 1, '2026-12-01 01:00:00', 37))
        con.execute('INSERT INTO dim_customer (customer_id, full_name, city, date_of_birth, valid_from, valid_to, is_current, loaded_at, batch_id) VALUES (?,?,?,?,?,?,?,?,?)',
                    (cid, full, c, dob, '2026-12-05', None, 1, '2026-12-06 01:00:00', 38))
        continue
    con.execute('INSERT INTO dim_customer (customer_id, full_name, city, date_of_birth, valid_from, valid_to, is_current, loaded_at, batch_id) VALUES (?,?,?,?,?,?,?,?,?)',
                (cid, full, c, dob, '2026-12-01', None, 1, '2026-12-01 01:00:00', 37))
# dim_account
con.execute(f"""INSERT INTO dim_account (account_id, customer_id, account_type, branch, status, opened_on, loaded_at, batch_id)
  SELECT account_id, customer_id, account_type, branch, status, opened_on, '{LOADED}', {BATCH} FROM src_accounts WHERE status = 'ACTIVE'""")
# fact_transaction
rows = cur.execute('''SELECT t.txn_id, t.account_id, t.txn_date, t.txn_type, t.amount, t.currency, t.channel, a.customer_id, r.rate_to_inr
  FROM src_transactions t JOIN src_accounts a ON a.account_id = t.account_id
  LEFT JOIN src_fx_rates r ON r.currency = t.currency AND r.rate_date = t.txn_date
  WHERE t.status <> 'CANCELLED' ORDER BY t.txn_id''').fetchall()
for (tid, aid, d, ty, amt, curr, ch, cid, rate) in rows:
    if tid >= 90118: break
    ak = cur.execute('SELECT account_key FROM dim_account WHERE account_id = ?', (aid,)).fetchone()
    ck = cur.execute('SELECT customer_key FROM dim_customer WHERE customer_id = ? AND valid_from <= ? ORDER BY valid_from DESC LIMIT 1', (cid, d)).fetchone()
    inr = round(amt * rate, 2) if curr == 'USD' and rate and d != '2026-12-07' else amt
    rec = (tid, ak[0] if ak else None, ck[0], d, ty, inr, ch, LOADED, BATCH)
    con.execute('INSERT INTO fact_transaction VALUES (?,?,?,?,?,?,?,?,?)', rec)
    if tid == 90037: con.execute('INSERT INTO fact_transaction VALUES (?,?,?,?,?,?,?,?,?)', rec)
con.commit()
print('warehouse:', {t: cur.execute(f'SELECT COUNT(*) FROM {t}').fetchone()[0] for t in ['dim_customer','dim_account','fact_transaction']})
