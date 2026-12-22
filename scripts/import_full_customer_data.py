
import pandas as pd
from pathlib import Path
from getpass import getpass
from sqlalchemy import create_engine, URL, inspect, text

# Folder containing this script and CSV files
folder = Path(__file__).resolve().parent

files = {
    "customer_churn_predictions_all": "customer_churn_predictions_all.csv",
    "customer_churn_shap_explanations_all": "customer_churn_shap_explanations_all.csv",
    "global_shap_feature_importance_all": "global_shap_feature_importance_all.csv"
}

# Read CSV files
dataframes = {}

for table, filename in files.items():
    df = pd.read_csv(folder / filename)
    df.columns = df.columns.str.lower()

    if "customerid" in df.columns:
        if df["customerid"].isna().any():
            raise ValueError(f"Missing customer IDs in {filename}")

        if df["customerid"].duplicated().any():
            raise ValueError(f"Duplicate customer IDs in {filename}")

    dataframes[table] = df
    print(f"{table}: {len(df)} rows, {len(df.columns)} columns")

# PostgreSQL connection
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

try:
    inspector = inspect(engine)

    # Check the two pre-created tables
    for table in [
        "customer_churn_predictions_all",
        "global_shap_feature_importance_all"
    ]:
        if not inspector.has_table(table, schema="public"):
            raise ValueError(f"Table does not exist: {table}")

        existing_columns = {
            col["name"]
            for col in inspector.get_columns(table, schema="public")
        }

        csv_columns = set(dataframes[table].columns)

        if existing_columns != csv_columns:
            raise ValueError(
                f"Column mismatch in {table}.\n"
                f"PostgreSQL: {existing_columns}\n"
                f"CSV: {csv_columns}"
            )

        with engine.connect() as conn:
            existing_rows = conn.execute(
                text(f'SELECT COUNT(*) FROM public."{table}"')
            ).scalar()

        if existing_rows != 0:
            raise ValueError(
                f"{table} is not empty. Found {existing_rows} rows."
            )

    # SHAP table must not exist; the script will create it
    if inspector.has_table(
        "customer_churn_shap_explanations_all",
        schema="public"
    ):
        raise ValueError(
            "SHAP table already exists. Check it before importing."
        )

    # Import all three datasets in one transaction
    with engine.begin() as conn:

        # Import predictions into existing table
        dataframes["customer_churn_predictions_all"].to_sql(
            name="customer_churn_predictions_all",
            con=conn,
            schema="public",
            if_exists="append",
            index=False
        )

        # Create SHAP table automatically with all CSV columns
        dataframes["customer_churn_shap_explanations_all"].to_sql(
            name="customer_churn_shap_explanations_all",
            con=conn,
            schema="public",
            if_exists="fail",
            index=False
        )

        # Add primary key to SHAP table
        conn.execute(text("""
            ALTER TABLE public.customer_churn_shap_explanations_all
            ADD PRIMARY KEY (customerid);
        """))

        # Import global SHAP importance
        dataframes["global_shap_feature_importance_all"].to_sql(
            name="global_shap_feature_importance_all",
            con=conn,
            schema="public",
            if_exists="append",
            index=False
        )

    # Verify imported row counts
    print("\nImport completed successfully!")

    with engine.connect() as conn:
        for table in files:
            count = conn.execute(
                text(f'SELECT COUNT(*) FROM public."{table}"')
            ).scalar()

            print(f"{table}: {count} rows")

finally:
    engine.dispose()












































