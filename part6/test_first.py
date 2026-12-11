# Two simple pytest tests: one checks a count, one checks for duplicates.


def test_every_source_customer_is_in_the_warehouse(db):
    source = db.execute("SELECT COUNT(*) FROM src_customers").fetchone()[0]
    loaded = db.execute(
        "SELECT COUNT(DISTINCT customer_id) FROM dim_customer"
    ).fetchone()[0]
    assert loaded == source


def test_no_duplicate_transactions(db):
    bad_rows = db.execute("""
        SELECT txn_id, COUNT(*) FROM fact_transaction
        GROUP BY txn_id HAVING COUNT(*) > 1
    """).fetchall()
    assert bad_rows == [], f"Loaded more than once: {bad_rows}"
