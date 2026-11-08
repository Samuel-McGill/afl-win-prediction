import os
import sqlite3
import pandas as pd

db_dir = "data"
db_path = os.path.join(db_dir, "afl.db")

connection = sqlite3.connect(db_path)

try:
    pd.read_csv("data/raw/results.csv").to_sql("raw_results", connection, if_exists="replace", index=False)
    pd.read_csv("data/raw/tips.csv").to_sql("raw_tips", connection, if_exists="replace", index=False)
    pd.read_excel("data/raw/afl.xlsx", sheet_name="Data", header=1).to_sql("raw_odds", connection, if_exists="replace", index=False)

# except Exception as e:
#     print(f"Error loading data into database: {e}")

finally:
    connection.close()