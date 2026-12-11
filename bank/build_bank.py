"""Builds qamadeeasy_bank.db: the source system (src_*) and the warehouse (dim_*, fact_*) loaded by the nightly ETL."""
import sqlite3, random, os
from datetime import date, timedelta
HERE = os.path.dirname(os.path.abspath(__file__)); DB = os.path.join(HERE, 'qamadeeasy_bank.db')
if os.path.exists(DB): os.remove(DB)
con = sqlite3.connect(DB); cur = con.cursor(); rnd = random.Random(7)
cur.executescript('''
CREATE TABLE src_customers (customer_id INTEGER PRIMARY KEY, first_name TEXT NOT NULL, last_name TEXT NOT NULL,
  city TEXT, date_of_birth TEXT, email TEXT, updated_at TEXT);
CREATE TABLE src_accounts (account_id INTEGER PRIMARY KEY, customer_id INTEGER NOT NULL REFERENCES src_customers(customer_id),
  account_type TEXT, branch TEXT, opened_on TEXT, status TEXT);
CREATE TABLE src_transactions (txn_id INTEGER PRIMARY KEY, account_id INTEGER NOT NULL REFERENCES src_accounts(account_id),
  txn_date TEXT, txn_type TEXT, amount REAL, currency TEXT, channel TEXT, status TEXT);
CREATE TABLE src_fx_rates (rate_date TEXT, currency TEXT, rate_to_inr REAL, PRIMARY KEY (rate_date, currency));
''')
first = ['Asha','Ravi','Meena','Arjun','Priya','Kiran','Divya','Suresh','Anita','Vikram','Lakshmi','Rahul','Sneha','Manoj','Kavya','Imran','Pooja','Naveen','Farah','Deepak']
last = ['Rao','Kumar','Iyer','Shetty','Nair','Reddy','Menon','Patil','Das','Singh','Gupta','Joshi','Pillai','Khan','Verma','Bose','Sharma','Hegde','Ali','Mehta']
cities = ['Bengaluru','Chennai','Pune','Hyderabad','Mumbai','Kochi','Delhi','Mysuru']
custs = []
for k in range(20):
    cid = 101 + k
    dob = date(1975, 1, 1) + timedelta(days=rnd.randint(0, 9000))
    city = cities[k % len(cities)]
    fn, ln = first[k], last[k]
    if cid == 108: city = ''                      # empty city in the source
    if cid == 113: city = None                    # missing city in the source
    if cid == 116: ln = 'Sharma  '                # trailing spaces in the source
    custs.append((cid, fn, ln, city, dob.isoformat(), f'{fn.lower()}.{ln.strip().lower()}@mail.test', '2026-12-01 09:00:00'))
cur.executemany('INSERT INTO src_customers VALUES (?,?,?,?,?,?,?)', custs)
accts = []; aid = 5001
for c in custs:
    for t in (['SAVINGS'] + (['CURRENT'] if c[0] % 3 == 0 else [])):
        st = 'CLOSED' if aid in (5007, 5019) else 'ACTIVE'
        accts.append((aid, c[0], t, ['MG Road','T Nagar','FC Road','Banjara Hills','Andheri'][aid % 5], (date(2020,1,1)+timedelta(days=rnd.randint(0,1500))).isoformat(), st)); aid += 1
cur.executemany('INSERT INTO src_accounts VALUES (?,?,?,?,?,?)', accts)
days = [date(2026, 12, d) for d in range(1, 11)]
for d in days:
    cur.execute('INSERT INTO src_fx_rates VALUES (?,?,?)', (d.isoformat(), 'USD', round(83.2 + rnd.random(), 2)))
txns = []; tid = 90001
for d in days:
    for _ in range(12):
        a = rnd.choice(accts)
        cur_ = 'USD' if rnd.random() < 0.15 else 'INR'
        amt = round(rnd.uniform(5, 400), 2) if cur_ == 'USD' else float(rnd.choice([250, 500, 1200, 1999, 2500, 4000, 7500, 12000, 25000]))
        txns.append((tid, a[0], d.isoformat(), rnd.choice(['CREDIT','DEBIT','DEBIT']), amt, cur_, rnd.choice(['UPI','CARD','NETBANKING','BRANCH']),
                     ('Cancelled' if tid == 90064 else 'CANCELLED') if tid in (90015, 90064, 90098) else 'SUCCESS')); tid += 1
cur.executemany('INSERT INTO src_transactions VALUES (?,?,?,?,?,?,?,?)', txns)
# customer 105 moved from Mumbai to Pune on 5 Dec (source keeps only the latest value)
cur.execute("UPDATE src_customers SET city='Pune', updated_at='2026-12-05 18:30:00' WHERE customer_id=105")
con.commit()
print('source:', {t: cur.execute(f'SELECT COUNT(*) FROM {t}').fetchone()[0] for t in ['src_customers','src_accounts','src_transactions','src_fx_rates']})
con.close()
