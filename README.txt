QAMadeEasy ETL & Data Testing - Practice Folder

bank/qamadeeasy_bank.db   The practice database: source tables (src_) and the warehouse loaded by the nightly ETL.
                          Open it in DB Browser for SQLite (Part 2, Chapter 1).
bank/build_bank.py        Rebuilds the source tables.
bank/etl.py               The nightly ETL job under test.
bank/etl_fixed.py         The same job with the Part 4 defects corrected (Part 6, Chapter 6).
part2 ... part7           Every SQL query from each part of the guide.
part6                     The Python + pytest check suite (Part 6). Install with: pip install -r part6/requirements.txt
.github/workflows         The GitHub Actions workflow that runs the checks (Part 6, Chapter 6).

To get the original data back at any time:
    python bank/build_bank.py
    python bank/etl.py
