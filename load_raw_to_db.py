import pandas as pd
from sqlalchemy import create_engine, text
from pathlib import Path

# --------------------------------------------------
# Database connection
# --------------------------------------------------
DB_USER = "postgres"
DB_PASSWORD = "Passw0rd"
DB_HOST = "localhost"
DB_PORT = "5432"
DB_NAME = "saas_analytics"

engine = create_engine(
    f"postgresql+psycopg2://{DB_USER}:{DB_PASSWORD}@{DB_HOST}:{DB_PORT}/{DB_NAME}"
)

# --------------------------------------------------
# Paths
# --------------------------------------------------
DATA_PATH = Path("data/")

TABLE_CONFIG = {
    "accounts.csv": "accounts",
    "users.csv": "users",
    "sessions.csv": "sessions",
    "events.csv": "events",
}

# --------------------------------------------------
# Load CSVs into raw schema
# --------------------------------------------------
def load_csv_to_postgres():
    for file_name, table_name in TABLE_CONFIG.items():
        file_path = DATA_PATH / file_name

        print(f"Loading {file_name} into raw.{table_name}")

        df = pd.read_csv(file_path, sep="|")

        df.to_sql(
            table_name,
            engine,
            schema="raw",
            if_exists="replace",   # overwrite for reproducibility
            index=False
        )
        
        # Validate row count after ingestion
        with engine.connect() as conn:
            result = conn.execute(
                text(f"SELECT COUNT(*) FROM raw.{table_name}")
            ).scalar()
        expected_rows = len(df)
        if result == expected_rows:
            print(f"Success: Loaded {result} rows into raw.{table_name}")
        else:
            print(f"Warning: Row count mismatch! Expected {expected_rows}, got {result}")

    print("All raw tables loaded successfully")


if __name__ == "__main__":
    load_csv_to_postgres()