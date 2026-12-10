import os
from contextlib import contextmanager

import psycopg
from dotenv import load_dotenv
from psycopg.rows import dict_row

load_dotenv()


@contextmanager
def connect():
    dsn = os.getenv("DATABASE_URL")
    if not dsn:
        raise psycopg.OperationalError("DATABASE_URL is missing")
    with psycopg.connect(dsn, row_factory=dict_row, connect_timeout=4,
                         options="-c search_path=library,pg_catalog -c timezone=Asia/Almaty") as conn:
        yield conn
