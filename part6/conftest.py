# Shared setup for every test: one database connection, opened once and closed at the end.
import sqlite3
from pathlib import Path
import pytest

DB_PATH = Path(__file__).parent.parent / "bank" / "qamadeeasy_bank.db"


@pytest.fixture(scope="session")
def db():
    connection = sqlite3.connect(DB_PATH)
    yield connection
    connection.close()
