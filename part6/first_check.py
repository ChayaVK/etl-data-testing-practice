# Your first data check in Python: are there duplicate transactions in the warehouse?
import sqlite3

DB_PATH = "../bank/qamadeeasy_bank.db"

connection = sqlite3.connect(DB_PATH)
sql = """
    SELECT txn_id, COUNT(*) AS times_loaded
    FROM fact_transaction
    GROUP BY txn_id
    HAVING COUNT(*) > 1
"""
bad_rows = connection.execute(sql).fetchall()
connection.close()

if len(bad_rows) == 0:
    print("PASS: every transaction is loaded once")
else:
    print(f"FAIL: {len(bad_rows)} transaction(s) loaded more than once")
    for row in bad_rows:
        print("   ", row)
