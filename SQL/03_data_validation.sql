
-- =====================================================
-- Project: Customer Churn Predictive BI
-- File: 03_data_validation.sql
-- Purpose: Validate imported datasets
-- =====================================================

-- 1. Verify record counts

SELECT 'telco_churn_cleaned' AS table_name,
       COUNT(*) AS total_records
FROM public.telco_churn_cleaned

UNION ALL

SELECT 'customer_churn_predictions',
       COUNT(*)
FROM public.customer_churn_predictions

UNION ALL

SELECT 'customer_churn_shap_explanations',
       COUNT(*)
FROM public.customer_churn_shap_explanations;


-- 2. Check duplicate customer IDs

SELECT customerid, COUNT(*)
FROM public.telco_churn_cleaned
GROUP BY customerid
HAVING COUNT(*) > 1;

SELECT customerid, COUNT(*)
FROM public.customer_churn_predictions
GROUP BY customerid
HAVING COUNT(*) > 1;

SELECT customerid, COUNT(*)
FROM public.customer_churn_shap_explanations
GROUP BY customerid
HAVING COUNT(*) > 1;


-- 3. Check missing customer IDs

SELECT
    'telco_churn_cleaned' AS table_name,
    COUNT(*) FILTER (WHERE customerid IS NULL) AS missing_ids
FROM public.telco_churn_cleaned

UNION ALL

SELECT
    'customer_churn_predictions',
    COUNT(*) FILTER (WHERE customerid IS NULL)
FROM public.customer_churn_predictions

UNION ALL

SELECT
    'customer_churn_shap_explanations',
    COUNT(*) FILTER (WHERE customerid IS NULL)
FROM public.customer_churn_shap_explanations;


-- 4. Check missing values in important prediction fields

SELECT
    COUNT(*) FILTER (
        WHERE actual_churn IS NULL
    ) AS missing_actual_churn,

    COUNT(*) FILTER (
        WHERE churn_probability IS NULL
    ) AS missing_probability,

    COUNT(*) FILTER (
        WHERE predicted_churn IS NULL
    ) AS missing_prediction,

    COUNT(*) FILTER (
        WHERE risk_category IS NULL
    ) AS missing_risk_category

FROM public.customer_churn_predictions;


-- 5. Check probability range

SELECT
    MIN(churn_probability) AS minimum_probability,
    MAX(churn_probability) AS maximum_probability,
    COUNT(*) FILTER (
        WHERE churn_probability < 0
           OR churn_probability > 1
    ) AS invalid_probabilities

FROM public.customer_churn_predictions;


-- 6. Check risk category distribution

SELECT
    risk_category,
    COUNT(*) AS customer_count
FROM public.customer_churn_predictions
GROUP BY risk_category
ORDER BY customer_count DESC;


-- 7. Check whether prediction and SHAP records match

SELECT
    COUNT(*) AS matched_customers
FROM public.customer_churn_predictions p
INNER JOIN public.customer_churn_shap_explanations s
    ON p.customerid = s.customerid;


-- 8. Find predictions without matching SHAP records

SELECT p.customerid
FROM public.customer_churn_predictions p
LEFT JOIN public.customer_churn_shap_explanations s
    ON p.customerid = s.customerid
WHERE s.customerid IS NULL;


-- 9. Find SHAP records without matching predictions

SELECT s.customerid
FROM public.customer_churn_shap_explanations s
LEFT JOIN public.customer_churn_predictions p
    ON s.customerid = p.customerid
WHERE p.customerid IS NULL;


-- 10. Check actual churn distribution

SELECT
    churn,
    COUNT(*) AS customer_count,
    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (), 2
    ) AS percentage
FROM public.telco_churn_cleaned
GROUP BY churn
ORDER BY churn;
