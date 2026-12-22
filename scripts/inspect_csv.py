import pandas as pd
from pathlib import Path

folder = Path(".")

files = [
    "customer_churn_predictions.csv",
    "telco_churn_cleaned.csv",
    "customer_churn_shap_explanations.csv"
]

for file in files:
    df = pd.read_csv(folder / file)

    print("\n" + "=" * 60)
    print(f"FILE: {file}")
    print(f"ROWS: {len(df)}")
    print(f"COLUMNS: {len(df.columns)}")
    print("\nCOLUMN NAMES:")
    print(df.columns.tolist())