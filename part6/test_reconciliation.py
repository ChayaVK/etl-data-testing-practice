# Source vs warehouse reconciliation with pandas: rows by key, and money per day.
import pandas as pd

EXPECTED_SQL = """
    SELECT t.txn_id, t.txn_date,
           CASE WHEN t.currency = 'USD' THEN ROUND(t.amount * r.rate_to_inr, 2)
                ELSE t.amount END AS amount_inr
    FROM src_transactions t
    LEFT JOIN src_fx_rates r ON r.rate_date = t.txn_date AND r.currency = t.currency
    WHERE UPPER(t.status) <> 'CANCELLED'
"""
LOADED_SQL = "SELECT txn_id, txn_date, amount_inr FROM fact_transaction"


def load_both(db):
    expected = pd.read_sql(EXPECTED_SQL, db)
    loaded = pd.read_sql(LOADED_SQL, db)
    return expected, loaded


def test_rows_match_by_key(db):
    expected, loaded = load_both(db)
    both = expected.merge(loaded.drop_duplicates("txn_id"), on="txn_id",
                          how="outer", indicator=True)
    missing = both.loc[both["_merge"] == "left_only", "txn_id"].tolist()
    extra = both.loc[both["_merge"] == "right_only", "txn_id"].tolist()
    assert missing == [] and extra == [], f"missing: {missing}  extra: {extra}"


def test_daily_amounts_reconcile(db):
    expected, loaded = load_both(db)
    per_day = pd.DataFrame({
        "expected_inr": expected.groupby("txn_date")["amount_inr"].sum().round(2),
        "loaded_inr": loaded.groupby("txn_date")["amount_inr"].sum().round(2),
    })
    per_day["difference"] = (per_day["loaded_inr"] - per_day["expected_inr"]).round(2)
    wrong_days = per_day[per_day["difference"] != 0]
    wrong_days.to_csv("recon_report.csv")
    assert wrong_days.empty, f"days that don't reconcile:\n{wrong_days}"
