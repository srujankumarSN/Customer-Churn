
-- =====================================================
-- Project: Customer Churn Predictive BI
-- File: 04_business_analysis.sql
-- Purpose: Business analysis and BI views
-- =====================================================


-- 1. Churn risk distribution

CREATE OR REPLACE VIEW public.v_churn_risk_distribution AS

SELECT
    risk_category,
    COUNT(*) AS customer_count,

    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (), 2
    ) AS customer_percentage,

    ROUND(
        AVG(churn_probability), 4
    ) AS average_churn_probability,

    COUNT(*) FILTER (
        WHERE actual_churn = 'Yes'
    ) AS actual_churned_customers

FROM public.customer_churn_predictions

GROUP BY risk_category;


-- 2. Churn analysis by contract type

CREATE OR REPLACE VIEW public.v_churn_by_contract AS

SELECT
    contract,
    COUNT(*) AS total_customers,

    COUNT(*) FILTER (
        WHERE churn = 'Yes'
    ) AS churned_customers,

    ROUND(
        COUNT(*) FILTER (
            WHERE churn = 'Yes'
        ) * 100.0 / COUNT(*), 2
    ) AS churn_rate

FROM public.telco_churn_cleaned

GROUP BY contract;


-- 3. Churn analysis by tenure group

CREATE OR REPLACE VIEW public.v_churn_by_tenure AS

SELECT
    CASE
        WHEN tenure <= 12 THEN '0-12 Months'
        WHEN tenure <= 24 THEN '13-24 Months'
        WHEN tenure <= 48 THEN '25-48 Months'
        ELSE '49-72 Months'
    END AS tenure_group,

    COUNT(*) AS total_customers,

    COUNT(*) FILTER (
        WHERE churn = 'Yes'
    ) AS churned_customers,

    ROUND(
        COUNT(*) FILTER (
            WHERE churn = 'Yes'
        ) * 100.0 / COUNT(*), 2
    ) AS churn_rate

FROM public.telco_churn_cleaned

GROUP BY 1;


-- 4. Churn analysis by payment method

CREATE OR REPLACE VIEW public.v_churn_by_payment_method AS

SELECT
    paymentmethod,
    COUNT(*) AS total_customers,

    COUNT(*) FILTER (
        WHERE churn = 'Yes'
    ) AS churned_customers,

    ROUND(
        COUNT(*) FILTER (
            WHERE churn = 'Yes'
        ) * 100.0 / COUNT(*), 2
    ) AS churn_rate

FROM public.telco_churn_cleaned

GROUP BY paymentmethod;


-- 5. Prediction model performance

CREATE OR REPLACE VIEW public.v_prediction_performance AS

WITH metrics AS (

    SELECT

        COUNT(*) FILTER (
            WHERE actual_churn = 'Yes'
              AND predicted_churn = 'Yes'
        ) AS true_positives,

        COUNT(*) FILTER (
            WHERE actual_churn = 'No'
              AND predicted_churn = 'Yes'
        ) AS false_positives,

        COUNT(*) FILTER (
            WHERE actual_churn = 'Yes'
              AND predicted_churn = 'No'
        ) AS false_negatives,

        COUNT(*) FILTER (
            WHERE actual_churn = 'No'
              AND predicted_churn = 'No'
        ) AS true_negatives,

        COUNT(*) AS total_predictions

    FROM public.customer_churn_predictions
)

SELECT
    true_positives,
    false_positives,
    false_negatives,
    true_negatives,
    total_predictions,

    ROUND(
        (true_positives + true_negatives) * 100.0 /
        NULLIF(total_predictions, 0), 2
    ) AS accuracy_percentage,

    ROUND(
        true_positives * 100.0 /
        NULLIF(true_positives + false_positives, 0), 2
    ) AS precision_percentage,

    ROUND(
        true_positives * 100.0 /
        NULLIF(true_positives + false_negatives, 0), 2
    ) AS recall_percentage,

    ROUND(
        2.0 * true_positives * 100.0 /
        NULLIF(
            2 * true_positives
            + false_positives
            + false_negatives, 0
        ), 2
    ) AS f1_percentage

FROM metrics;


-- 6. Customer-level prediction details

CREATE OR REPLACE VIEW public.v_customer_prediction_details AS

SELECT
    p.customerid,
    p.contract,
    p.tenure,
    p.monthlycharges,
    p.actual_churn,
    p.churn_probability,
    p.predicted_churn,
    p.risk_category

FROM public.customer_churn_predictions p;


-- =====================================================
-- 7. Verify analytical views
-- =====================================================

SELECT * FROM public.v_churn_risk_distribution;

SELECT * FROM public.v_churn_by_contract;

SELECT * FROM public.v_churn_by_tenure;

SELECT * FROM public.v_churn_by_payment_method;

SELECT * FROM public.v_prediction_performance;

SELECT * FROM public.v_customer_prediction_details
LIMIT 10;





























WITH customer_shap AS (
    SELECT
        s.customerid,
        features.feature,
        (features.shap_value::text)::double precision AS shap_value
    FROM customer_churn_shap_explanations s
    CROSS JOIN LATERAL
        jsonb_each(to_jsonb(s) - 'customerid')
        AS features(feature, shap_value)
)
SELECT
    feature,
    ROUND(shap_value::numeric, 4) AS shap_contribution,
    CASE
        WHEN shap_value > 0 THEN 'Pushes towards churn'
        WHEN shap_value < 0 THEN 'Pushes away from churn'
        ELSE 'No contribution'
    END AS contribution_direction
FROM customer_shap
WHERE customerid = '0004-TLHLJ'
ORDER BY ABS(shap_value) DESC
LIMIT 10;
