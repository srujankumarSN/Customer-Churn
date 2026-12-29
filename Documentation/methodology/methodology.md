# Research Methodology

## 1. Research Topic

**Integrating Predictive Churn Analytics into Business Intelligence Workflows for Customer Retention in Subscription Services**

## 2. Research Objective

The objective of this project is to investigate how predictive churn analytics and explainable artificial intelligence can be integrated into Business Intelligence workflows to support customer retention decision-making in subscription-based services.

The project combines predictive modelling, customer-level explanations, SQL analytics, and interactive dashboards to provide actionable insights for business stakeholders.

## 3. Dataset Description

The project uses the IBM Telco Customer Churn dataset.

- Total observations: 7,043 customers.
- Original variables: 21.
- Target variable: Churn.
- Prediction classes: Yes and No.

The dataset includes customer demographics, subscription services, account information, contract types, payment methods, and billing information.

## 4. Research Workflow

The methodology follows a structured data science workflow inspired by the CRISP-DM framework.

### 4.1 Business Understanding

The business problem is customer attrition in subscription-based services.

The analytical objective is to identify customers with a higher predicted likelihood of churn and understand the factors contributing to their predictions.

### 4.2 Data Understanding

Exploratory Data Analysis was conducted to examine:

- Dataset structure and data types.
- Customer distribution and churn proportions.
- Contract types and churn behaviour.
- Customer tenure.
- Payment methods.
- Monthly and total charges.

### 4.3 Data Preparation

Data preparation included:

- Cleaning and validating customer records.
- Converting numerical and categorical variables into appropriate formats.
- Handling blank values in `TotalCharges` associated with zero-tenure customers.
- Separating customer identifiers and the target variable from model features.
- Preparing data for model training.

### 4.4 Model Development

A Logistic Regression classification pipeline was developed using Scikit-learn.

The dataset was divided into:
- Training set: 5,634 customers.
- Test set: 1,409 customers.

The pipeline includes preprocessing of numerical and categorical variables followed by Logistic Regression classification.

Class weighting was used to address class imbalance.

### 4.5 Model Evaluation

The model was evaluated on the independent test set.

A classification threshold of 0.45 was selected to prioritise churn detection.

| Metric | Result |
|---|---:|
| Accuracy | 71.82% |
| Precision | 48.23% |
| Recall | 83.69% |
| F1-score | 61.19% |

The evaluation uses the held-out test set and is kept separate from subsequent full-population predictions.

### 4.6 Full-Population Prediction

After model evaluation, the trained Logistic Regression pipeline was applied to all 7,043 customer records.

For each customer, the workflow generated:

- Churn probability.
- Predicted churn class.
- Risk category.

Risk categories were defined as:

| Category | Churn probability |
|---|---|
| Low | Below 0.30 |
| Medium | 0.30 to below 0.60 |
| High | 0.60 and above |

These categories support customer prioritisation in the BI workflow.

### 4.7 Explainable AI Using SHAP

SHAP (SHapley Additive exPlanations) was applied to interpret the Logistic Regression model.

Two levels of explanation were generated:

**Global explanation**

Mean absolute SHAP values were calculated across the customer population to identify the features with the greatest overall influence on model predictions.

**Individual explanation**

Customer-level SHAP values were generated to explain the direction and magnitude of feature contributions for individual predictions.

The five most influential features for each selected customer were identified using absolute SHAP values.

SHAP values explain model behaviour and should not be interpreted as causal effects.

### 4.8 PostgreSQL Integration

PostgreSQL was used to store and organise:

- Cleaned customer data.
- Original test-set model predictions.
- Full-population customer predictions.
- Full-population SHAP explanations.
- Global SHAP feature importance.

SQL queries and views were developed to support churn analysis, risk distribution, customer-level exploration, and business reporting.

### 4.9 Business Intelligence Integration

Metabase was selected to build three interactive dashboards.

1. **Customer Churn Overview:** Explores churn patterns by contract, tenure, and payment method.
2. **Predictive Churn Analytics:** Presents customer risk categories, churn probabilities, and model evaluation results.
3. **Explainable Churn Analytics:** Presents global feature importance and individual customer SHAP explanations.

A customer identifier filter connects the individual customer explanation visuals.

## 5. Research Limitations

- The dataset represents a historical customer population.
- Predictive performance is assessed using a held-out test set.
- Full-population predictions are not an independent evaluation of model performance.
- SHAP explanations describe model contributions, not causal relationships.
- The project does not measure the actual effectiveness of retention interventions.
- Risk thresholds represent analytical choices and may require business validation.

## 6. Expected Research Contribution

The project demonstrates how predictive churn modelling and explainable AI can be integrated into a Business Intelligence workflow.

Rather than presenting predictions as isolated machine learning outputs, the approach connects customer risk scores and explanations to SQL-based analytics and interactive dashboards.

This provides a framework for supporting data-driven customer retention decisions in subscription-based businesses.
