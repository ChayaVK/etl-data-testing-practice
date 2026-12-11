QAMadeEasy ETL & Data Testing - Practice Folder

bank/qamadeeasy_bank.db   The practice database: source tables (src_) and the warehouse
                          loaded by the nightly ETL. Open it in DB Browser for SQLite
                          with File > Open Database Read Only (Part 2, Chapter 1).
bank/build_bank.py        Rebuilds the source tables from scratch.
bank/etl.py               The nightly ETL job you test (Parts 4 to 6).
bank/etl_fixed.py         The same job after the developers' fixes (Part 6).
part2 ... part7           Every SQL query of each part. Each query starts with a heading
                          in square brackets that matches its title in the guide.
part6                     The Python + pytest check suite (Part 6).
                          Install with: pip install -r part6/requirements.txt
.github/workflows         The GitHub Actions workflow that runs the checks (Part 6).

To get the original data back at any time, close DB Browser for SQLite first, then run
from this folder:
    python bank/build_bank.py
    python bank/etl.py
(On a Mac, use python3.)
