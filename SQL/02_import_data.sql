
-- =====================================================
-- Project: Customer Churn Predictive BI
-- File: 02_import_data.sql
-- Purpose: Import processed CSV datasets
-- =====================================================



\copy public.telco_churn_cleaned FROM '/Users/srujankumardarshanam/Downloads/VS CODE PROJECTS/Customer-Churn-BI-Research/DATA/PROCESSED_DATA/telco_churn_cleaned.csv' WITH (FORMAT CSV, HEADER TRUE);

\copy public.customer_churn_predictions FROM '/Users/srujankumardarshanam/Downloads/VS CODE PROJECTS/Customer-Churn-BI-Research/DATA/PROCESSED_DATA/customer_churn_predictions.csv' WITH (FORMAT CSV, HEADER TRUE);

\copy public.customer_churn_shap_explanations FROM '/Users/srujankumardarshanam/Downloads/VS CODE PROJECTS/Customer-Churn-BI-Research/DATA/PROCESSED_DATA/customer_churn_shap_explanations.csv' WITH (FORMAT CSV, HEADER TRUE);
