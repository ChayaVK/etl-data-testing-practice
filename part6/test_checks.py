# Runs every SQL check in the checks folder as its own test.
# A check returns the rows that break a rule, so the test passes when it returns 0 rows.
from pathlib import Path
import pytest

CHECKS = sorted((Path(__file__).parent / "checks").glob("*.sql"))


def read_check(path):
    sql = path.read_text()
    header = sql.splitlines()[0]                      # -- rule: F1 | completeness | title
    rule, family, title = [part.strip() for part in header[len("-- rule:"):].split("|")]
    return rule, family, title, sql


@pytest.mark.parametrize("check_file", CHECKS, ids=[c.stem for c in CHECKS])
def test_data_check(db, check_file):
    rule, family, title, sql = read_check(check_file)
    bad_rows = db.execute(sql).fetchall()
    sample = "\n".join(f"    {row}" for row in bad_rows[:5])
    assert len(bad_rows) == 0, (
        f"[{rule} · {family}] {title}\n{len(bad_rows)} row(s) break the rule:\n{sample}"
    )
