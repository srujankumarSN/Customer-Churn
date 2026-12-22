
-- =====================================================
-- Project: Customer Churn Predictive BI
-- File: 01_create_tables.sql
-- Purpose: Create database tables
-- Database: customer_churn_bi
-- Schema: public
-- =====================================================

-- 1. Cleaned Telco customer dataset

CREATE TABLE IF NOT EXISTS public.telco_churn_cleaned (
    customerid VARCHAR(20) PRIMARY KEY,
    gender VARCHAR(10),
    seniorcitizen INTEGER,
    partner VARCHAR(5),
    dependents VARCHAR(5),
    tenure INTEGER,
    phoneservice VARCHAR(5),
    multiplelines VARCHAR(30),
    internetservice VARCHAR(30),
    onlinesecurity VARCHAR(30),
    onlinebackup VARCHAR(30),
    deviceprotection VARCHAR(30),
    techsupport VARCHAR(30),
    streamingtv VARCHAR(30),
    streamingmovies VARCHAR(30),
    contract VARCHAR(30),
    paperlessbilling VARCHAR(5),
    paymentmethod VARCHAR(50),
    monthlycharges NUMERIC(10,2),
    totalcharges NUMERIC(10,2),
    churn VARCHAR(5)
);

-- 2. Customer churn predictions

CREATE TABLE IF NOT EXISTS public.customer_churn_predictions (
    customerid VARCHAR(20) PRIMARY KEY,
    gender VARCHAR(10),
    seniorcitizen INTEGER,
    partner VARCHAR(5),
    dependents VARCHAR(5),
    tenure INTEGER,
    phoneservice VARCHAR(5),
    multiplelines VARCHAR(30),
    internetservice VARCHAR(30),
    onlinesecurity VARCHAR(30),
    onlinebackup VARCHAR(30),
    deviceprotection VARCHAR(30),
    techsupport VARCHAR(30),
    streamingtv VARCHAR(30),
    streamingmovies VARCHAR(30),
    contract VARCHAR(30),
    paperlessbilling VARCHAR(5),
    paymentmethod VARCHAR(50),
    monthlycharges NUMERIC(10,2),
    totalcharges NUMERIC(10,2),
    actual_churn VARCHAR(5),
    churn_probability NUMERIC(8,6),
    predicted_churn VARCHAR(5),
    risk_category VARCHAR(10)
);

-- 3. Customer SHAP explanations

CREATE TABLE IF NOT EXISTS public.customer_churn_shap_explanations (
    customerid VARCHAR(20) PRIMARY KEY,
    num__seniorcitizen DOUBLE PRECISION,
    num__tenure DOUBLE PRECISION,
    num__monthlycharges DOUBLE PRECISION,
    num__totalcharges DOUBLE PRECISION,
    cat__gender_female DOUBLE PRECISION,
    cat__gender_male DOUBLE PRECISION,
    cat__partner_no DOUBLE PRECISION,
    cat__partner_yes DOUBLE PRECISION,
    cat__dependents_no DOUBLE PRECISION,
    cat__dependents_yes DOUBLE PRECISION,
    cat__phoneservice_no DOUBLE PRECISION,
    cat__phoneservice_yes DOUBLE PRECISION,
    cat__multiplelines_no DOUBLE PRECISION,
    cat__multiplelines_no_phone_service DOUBLE PRECISION,
    cat__multiplelines_yes DOUBLE PRECISION,
    cat__internetservice_dsl DOUBLE PRECISION,
    cat__internetservice_fiber_optic DOUBLE PRECISION,
    cat__internetservice_no DOUBLE PRECISION,
    cat__onlinesecurity_no DOUBLE PRECISION,
    cat__onlinesecurity_no_internet_service DOUBLE PRECISION,
    cat__onlinesecurity_yes DOUBLE PRECISION,
    cat__onlinebackup_no DOUBLE PRECISION,
    cat__onlinebackup_no_internet_service DOUBLE PRECISION,
    cat__onlinebackup_yes DOUBLE PRECISION,
    cat__deviceprotection_no DOUBLE PRECISION,
    cat__deviceprotection_no_internet_service DOUBLE PRECISION,
    cat__deviceprotection_yes DOUBLE PRECISION,
    cat__techsupport_no DOUBLE PRECISION,
    cat__techsupport_no_internet_service DOUBLE PRECISION,
    cat__techsupport_yes DOUBLE PRECISION,
    cat__streamingtv_no DOUBLE PRECISION,
    cat__streamingtv_no_internet_service DOUBLE PRECISION,
    cat__streamingtv_yes DOUBLE PRECISION,
    cat__streamingmovies_no DOUBLE PRECISION,
    cat__streamingmovies_no_internet_service DOUBLE PRECISION,
    cat__streamingmovies_yes DOUBLE PRECISION,
    cat__contract_month_to_month DOUBLE PRECISION,
    cat__contract_one_year DOUBLE PRECISION,
    cat__contract_two_year DOUBLE PRECISION,
    cat__paperlessbilling_no DOUBLE PRECISION,
    cat__paperlessbilling_yes DOUBLE PRECISION,
    cat__paymentmethod_bank_transfer_automatic DOUBLE PRECISION,
    cat__paymentmethod_credit_card_automatic DOUBLE PRECISION,
    cat__paymentmethod_electronic_check DOUBLE PRECISION,
    cat__paymentmethod_mailed_check DOUBLE PRECISION
);

-- Verify database

SELECT current_database();

-- List project tables

SELECT table_schema, table_name
FROM information_schema.tables
WHERE table_schema = 'public'
  AND table_type = 'BASE TABLE'
ORDER BY table_name;
