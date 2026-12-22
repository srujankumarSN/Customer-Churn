-- Full customer predictions
CREATE TABLE customer_churn_predictions_all (
    customerid VARCHAR(20) PRIMARY KEY,
    actual_churn VARCHAR(5),
    churn_probability DOUBLE PRECISION,
    predicted_churn VARCHAR(5),
    risk_category VARCHAR(10)
);

-- Full customer SHAP explanations
CREATE TABLE customer_churn_shap_explanations_all (
    customerid VARCHAR(20) PRIMARY KEY
);

-- Global SHAP importance
CREATE TABLE global_shap_feature_importance_all (
    feature VARCHAR(255) PRIMARY KEY,
    mean_absolute_shap DOUBLE PRECISION
);


DROP TABLE customer_churn_shap_explanations_all;




-- Verify the data in PostgreSQL

SELECT
    (SELECT COUNT(*) FROM customer_churn_predictions_all)
        AS prediction_rows,

    (SELECT COUNT(*) FROM customer_churn_shap_explanations_all)
        AS shap_rows,

    (SELECT COUNT(*) FROM global_shap_feature_importance_all)
        AS global_shap_features;



-- Update the six existing views

SELECT
    viewname,
    definition
FROM pg_views
WHERE schemaname = 'public'
ORDER BY viewname;

-- Only two views need updating. The other four can remain unchanged.

-- Existing                         view	        Action	Reason
-- v_churn_by_contract	            Keep	        Already uses all 7,043 customers
-- v_churn_by_payment_method	    Keep	        Already uses all 7,043 customers
-- v_churn_by_tenure	            Keep	        Already uses all 7,043 customers
-- v_churn_risk_distribution	    Update	        Currently uses 1,409 predictions
-- v_customer_prediction_details	Update	        Currently uses 1,409 predictions
-- v_prediction_performance	        Keep	        Preserve independent test-set metrics




-- Update the risk distribution view

CREATE OR REPLACE VIEW v_churn_risk_distribution AS
SELECT
    risk_category,
    COUNT(*) AS customer_count,
    ROUND(
        COUNT(*)::numeric * 100.0 /
        SUM(COUNT(*)) OVER (), 2
    ) AS customer_percentage,
    ROUND(AVG(churn_probability)::numeric, 4)
        AS average_churn_probability,
    COUNT(*) FILTER (
        WHERE actual_churn = 'Yes'
    ) AS actual_churned_customers
FROM customer_churn_predictions_all
GROUP BY risk_category;


-- Update customer prediction details

CREATE OR REPLACE VIEW v_customer_prediction_details AS
SELECT
    p.customerid::varchar(20) AS customerid,
    d.contract::varchar(30) AS contract,
    d.tenure::integer AS tenure,
    d.monthlycharges::numeric(10,2) AS monthlycharges,
    p.actual_churn::varchar(5) AS actual_churn,
    p.churn_probability::numeric(8,6) AS churn_probability,
    p.predicted_churn::varchar(5) AS predicted_churn,
    p.risk_category::varchar(10) AS risk_category
FROM customer_churn_predictions_all p
JOIN telco_churn_cleaned d
    ON p.customerid = d.customerid;


SELECT COUNT(*) AS total_customers
FROM v_customer_prediction_details;




SELECT
    risk_category,
    customer_count,
    customer_percentage,
    average_churn_probability,
    actual_churned_customers
FROM v_churn_risk_distribution
ORDER BY
    CASE risk_category
        WHEN 'High' THEN 1
        WHEN 'Medium' THEN 2
        WHEN 'Low' THEN 3
    END;




SELECT
    COUNT(*) AS total_customers,
    COUNT(DISTINCT customerid) AS unique_customers,
    COUNT(*) FILTER (
        WHERE customerid = '3668-QPYBK'
    ) AS example_customer_found
FROM customer_churn_shap_explanations_all;




SELECT
    feature,
    mean_absolute_shap
FROM global_shap_feature_importance_all
ORDER BY mean_absolute_shap DESC
LIMIT 10;
