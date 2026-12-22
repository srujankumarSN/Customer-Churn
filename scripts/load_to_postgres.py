
import pandas as pd
from pathlib import Path
from getpass import getpass
from sqlalchemy import create_engine, URL, inspect, text

# --------------------------------------------------
# 1. File locations
# --------------------------------------------------

folder = Path(__file__).resolve().parent

files = {
    "telco_churn_cleaned": "telco_churn_cleaned.csv",
    "customer_churn_predictions": "customer_churn_predictions.csv",
    "customer_churn_shap_explanations": "customer_churn_shap_explanations.csv"
}

# --------------------------------------------------
# 2. Read CSV files
# --------------------------------------------------

dataframes = {}

for table, filename in files.items():
    df = pd.read_csv(folder / filename)

    # PostgreSQL existing columns are lowercase
    df.columns = df.columns.str.lower()

    if df["customerid"].isna().any():
        raise ValueError(f"{filename} contains missing customer IDs.")

    if df["customerid"].duplicated().any():
        raise ValueError(f"{filename} contains duplicate customer IDs.")

    dataframes[table] = df

    print(f"{table}: {df.shape[0]} rows, {df.shape[1]} columns")

# --------------------------------------------------
# 3. PostgreSQL connection
# --------------------------------------------------

password = getpass("Enter PostgreSQL password: ")

url = URL.create(
    drivername="postgresql+psycopg2",
    username="churn_user",
    password=password,
    host="127.0.0.1",
    port=5432,
    database="customer_churn_bi"
)

engine = create_engine(url)

# --------------------------------------------------
# 4. Validate tables before importing
# --------------------------------------------------

inspector = inspect(engine)

with engine.connect() as conn:

    existing_columns = {
        col["name"]
        for col in inspector.get_columns(
            "customer_churn_predictions",
            schema="public"
        )
    }

    csv_columns = set(
        dataframes["customer_churn_predictions"].columns
    )

    if existing_columns != csv_columns:
        raise ValueError(
            "Prediction CSV columns do not match "
            "the existing PostgreSQL table."
        )

    existing_rows = conn.execute(
        text("""
            SELECT COUNT(*)
            FROM public.customer_churn_predictions
        """)
    ).scalar()

    if existing_rows != 0:
        raise ValueError(
            "Prediction table is not empty. "
            "Import stopped to prevent duplicates."
        )

    for table in [
        "telco_churn_cleaned",
        "customer_churn_shap_explanations"
    ]:
        if inspector.has_table(table, schema="public"):
            raise ValueError(
                f"Table {table} already exists. "
                "Import stopped to avoid overwriting it."
            )

# --------------------------------------------------
# 5. Load all three tables
# --------------------------------------------------

with engine.begin() as conn:

    # Existing table: preserve its structure and primary key
    dataframes["customer_churn_predictions"].to_sql(
        name="customer_churn_predictions",
        con=conn,
        schema="public",
        if_exists="append",
        index=False
    )

    # New table: cleaned customer dataset
    dataframes["telco_churn_cleaned"].to_sql(
        name="telco_churn_cleaned",
        con=conn,
        schema="public",
        if_exists="fail",
        index=False
    )

    # New table: SHAP explanations
    dataframes["customer_churn_shap_explanations"].to_sql(
        name="customer_churn_shap_explanations",
        con=conn,
        schema="public",
        if_exists="fail",
        index=False
    )

    # Add primary keys to the newly created tables
    conn.execute(text("""
        ALTER TABLE public.telco_churn_cleaned
        ADD PRIMARY KEY (customerid);
    """))

    conn.execute(text("""
        ALTER TABLE public.customer_churn_shap_explanations
        ADD PRIMARY KEY (customerid);
    """))

# --------------------------------------------------
# 6. Verify imported records
# --------------------------------------------------

print("\n========== IMPORT VERIFICATION ==========")

with engine.connect() as conn:

    for table, df in dataframes.items():

        count = conn.execute(
            text(f'SELECT COUNT(*) FROM public."{table}"')
        ).scalar()

        print(
            f"{table}: {count} rows "
            f"(expected: {len(df)})"
        )

print("\nAll three datasets imported successfully!")

engine.dispose()
