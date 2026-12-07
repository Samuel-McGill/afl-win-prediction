import os
import sqlite3
import pandas as pd

db_dir = "data"
db_path = os.path.join(db_dir, "afl.db")
connection = None

def load_raw(connection):
    pd.read_csv("data/raw/results.csv").to_sql("raw_results", connection, if_exists="replace", index=False)
    pd.read_csv("data/raw/tips.csv", low_memory=False).to_sql("raw_tips", connection, if_exists="replace", index=False)
    pd.read_excel("data/raw/afl.xlsx", sheet_name="Data", header=1).to_sql("raw_odds", connection, if_exists="replace", index=False)
    print("Raw data loaded successfully into the database.")

try:
    if os.path.exists(db_path):
        os.remove(db_path)
    connection = sqlite3.connect(db_path)
    load_raw(connection)
    with open("sql/create_tables.sql") as f:
        sql_script = f.read()
        connection.executescript(sql_script)
    print("Database created successfully at:", db_path)

finally:
    if connection:
        connection.close()