# Customer-Churn
End-to-end customer churn prediction and explainable business intelligence project using Python, PostgreSQL, SQL, SHAP, and Metabase.

# Customer Churn Prediction & Explainable Business Intelligence

An end-to-end data science and business intelligence project that combines customer churn prediction, explainable AI, SQL analytics, and interactive dashboards to support customer retention decision-making.

## Project Overview

Customer churn is a major challenge for subscription-based businesses. Identifying customers who are likely to leave helps organisations understand customer behaviour and prioritise retention efforts.

This project develops an integrated predictive analytics and Business Intelligence workflow using the IBM Telco Customer Churn dataset.

The project focuses on:
- Customer churn analysis and exploration.
- Predictive churn modelling using Logistic Regression.
- Customer-level churn risk classification.
- Explainable AI using SHAP.
- SQL-based business analysis using PostgreSQL.
- Interactive dashboards using Metabase.

## Technology Stack

| Area | Technologies |
|---|---|
| Programming | Python |
| Data Analysis | Pandas, NumPy |
| Machine Learning | Scikit-learn, Logistic Regression |
| Explainable AI | SHAP |
| Database | PostgreSQL |
| Query Language | SQL |
| Business Intelligence | Metabase |
| Development | Jupyter Notebook, VS Code |

## Dataset

**Source:** IBM Telco Customer Churn dataset.

- 7,043 customer records.
- 21 original variables.
- Customer demographics, subscription services, contract information, billing details, and churn status.

The dataset was used for exploratory analysis, model development, and customer-level predictive analysis.

## Methodology

The project follows a structured analytical workflow:

1. Data preparation and cleaning.
2. Exploratory Data Analysis (EDA).
3. Train-test split and predictive modelling.
4. Model evaluation and threshold selection.
5. Full-population churn prediction.
6. Customer-level SHAP explanations.
7. Global feature importance analysis.
8. PostgreSQL business analysis.
9. Metabase dashboard development.

## Machine Learning Model

A Logistic Regression pipeline was developed using preprocessing and classification.

The model was evaluated on an independent test set of 1,409 customers using a classification threshold of 0.45.

### Test-set performance

| Metric | Result |
|---|---:|
| Accuracy | 71.82% |
| Precision | 48.23% |
| Recall | 83.69% |
| F1-score | 61.19% |

The selected threshold prioritises identifying customers at risk of churn, resulting in higher recall.

**Important:** These metrics represent independent test-set evaluation, not predictions on the complete dataset.

## Full-Population Churn Predictions

After model evaluation, the trained model was applied to all 7,043 customers to generate customer-level churn probabilities and risk categories.

| Risk Category | Customers | Percentage |
|---|---:|---:|
| High | 2,350 | 33.37% |
| Medium | 1,718 | 24.39% |
| Low | 2,975 | 42.24% |

Risk categories are based on predicted churn probabilities:
- Low: below 0.30
- Medium: 0.30 to below 0.60
- High: 0.60 and above

## Explainable AI — SHAP

SHAP (SHapley Additive exPlanations) was used to understand the factors contributing to individual churn predictions.

The global feature importance analysis identified the following leading features:

1. Customer tenure.
2. Monthly charges.
3. Total charges.
4. Fiber optic internet service.
5. Month-to-month contract.

The individual explanations provide positive and negative SHAP values, indicating whether each feature increases or decreases the model's predicted churn score.

## PostgreSQL and Business Intelligence

PostgreSQL was used to store customer information, predictions, and SHAP explanations.

SQL queries and views support:
- Churn analysis by contract type.
- Churn analysis by customer tenure.
- Churn analysis by payment method.
- Customer risk distribution.
- Model prediction performance.
- Individual customer prediction and SHAP analysis.

Metabase was used to build three interactive dashboards:

1. Customer Churn Overview.
2. Predictive Churn Analytics.
3. Explainable Churn Analytics.

## Repository Structure

```text
Customer-Churn-BI-Research/
│
├── NOTEBOOKS/
│   └── EDA.ipynb
│
├── SQL/
│   ├── 01_create_tables.sql
│   ├── 02_import_data.sql
│   ├── 03_data_validation.sql
│   ├── 04_business_analysis.sql
│   └── 05_create_full_customer_tables.sql
│
├── scripts/
│   ├── import_full_customer_data.py
│   ├── inspect_csv.py
│   └── load_to_postgres.py
│
├── Documentation/
│   ├── methodology/
│   └── dashboard_screenshots/
│
└── README.md
```

## Business Insights

The analysis highlights several patterns:

- Month-to-month customers have substantially higher churn than customers on longer-term contracts.
- Customers with shorter tenure show higher churn rates.
- Electronic check users have higher observed churn than customers using automatic payment methods.
- Customer tenure, monthly charges, and contract characteristics are important contributors to model predictions.

These findings can help businesses identify customer segments that warrant further investigation and retention planning.

## Limitations

- Predictive performance is evaluated using a held-out test set.
- Full-population predictions are generated using the trained model and should not be interpreted as independent model validation.
- SHAP explains model behaviour; it does not establish causal relationships.
- Retention campaign effectiveness and actual post-intervention churn reduction were not measured in this project.

## Future Improvements

- Develop additional predictive models and compare performance.
- Explore customer segmentation.
- Improve dashboard interactivity and reporting.
- Develop a framework for monitoring churn predictions over time.
- Evaluate retention strategies using real intervention data.

## Author

**Srujan Kumar Darshanam**

MSc Data Science & Business Analysis

EDC Paris Business School

**Areas of Interest:** Data Analytics | Business Intelligence | SQL | Python | Predictive Analytics | Explainable AI
