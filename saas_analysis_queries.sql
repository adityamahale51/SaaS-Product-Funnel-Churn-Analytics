-- ============================================================================
-- PROJECT 2: SAAS PRODUCT FUNNEL, FEATURE ADOPTION & CHURN ANALYSIS (MySQL)
-- ============================================================================

CREATE DATABASE IF NOT EXISTS saas_product_analytics;
USE saas_product_analytics;

-- 1. Schema Definition (Star Schema)
CREATE TABLE IF NOT EXISTS users (
    user_id VARCHAR(20) PRIMARY KEY,
    signup_date DATE,
    acquisition_channel VARCHAR(50),
    company_size VARCHAR(30),
    country VARCHAR(30),
    completed_onboarding TINYINT,
    signup_month VARCHAR(10)
);

CREATE TABLE IF NOT EXISTS feature_events (
    event_id INT PRIMARY KEY,
    user_id VARCHAR(20),
    event_date DATE,
    feature_name VARCHAR(50),
    session_duration_mins DECIMAL(6,2),
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

CREATE TABLE IF NOT EXISTS subscriptions (
    sub_id VARCHAR(20) PRIMARY KEY,
    user_id VARCHAR(20),
    plan_name VARCHAR(30),
    mrr_usd DECIMAL(10,2),
    sub_start_date DATE,
    is_churned TINYINT,
    churn_reason VARCHAR(50),
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

-- ============================================================================
-- BUSINESS QUERIES (CTEs, Window Functions, Funnel & Cohort Metrics)
-- ============================================================================

-- Q1: Acquisition Channel ROI (Signups, Onboarding %, Paid Conversion %, & Net Active MRR)
SELECT 
    u.acquisition_channel,
    COUNT(DISTINCT u.user_id) AS total_signups,
    ROUND(AVG(u.completed_onboarding) * 100, 1) AS onboarding_rate_pct,
    COUNT(DISTINCT s.sub_id) AS paid_conversions,
    ROUND(COUNT(DISTINCT s.sub_id) * 100.0 / COUNT(DISTINCT u.user_id), 1) AS conversion_rate_pct,
    SUM(CASE WHEN s.is_churned = 0 THEN s.mrr_usd ELSE 0 END) AS active_mrr_usd
FROM users u
LEFT JOIN subscriptions s ON u.user_id = s.user_id
GROUP BY u.acquisition_channel
ORDER BY active_mrr_usd DESC;

-- Q2: Onboarding Impact on Time-to-Convert & Paid Conversion Rate
SELECT 
    CASE WHEN u.completed_onboarding = 1 THEN 'Completed Onboarding' ELSE 'Skipped Onboarding' END AS onboarding_status,
    COUNT(DISTINCT u.user_id) AS total_users,
    COUNT(DISTINCT s.sub_id) AS converted_users,
    ROUND(COUNT(DISTINCT s.sub_id) * 100.0 / COUNT(DISTINCT u.user_id), 1) AS conversion_rate_pct,
    ROUND(AVG(DATEDIFF(s.sub_start_date, u.signup_date)), 1) AS avg_days_to_convert
FROM users u
LEFT JOIN subscriptions s ON u.user_id = s.user_id
GROUP BY u.completed_onboarding;

-- Q3: Feature Adoption vs. Churn Rate (Which features retain paid customers?)
WITH user_features AS (
    SELECT DISTINCT s.user_id, s.is_churned, f.feature_name
    FROM subscriptions s
    JOIN feature_events f ON s.user_id = f.user_id
)
SELECT 
    feature_name,
    COUNT(DISTINCT user_id) AS active_paid_users_using_feature,
    ROUND(AVG(is_churned) * 100, 1) AS churn_rate_pct,
    ROUND(AVG(AVG(is_churned) * 100) OVER (), 1) AS overall_avg_churn_pct
FROM user_features
GROUP BY feature_name
ORDER BY churn_rate_pct ASC;

-- Q4: Monthly Signup Cohort Conversion & MRR Trend (Using LAG Window Function)
WITH monthly_metrics AS (
    SELECT 
        u.signup_month,
        COUNT(DISTINCT u.user_id) AS signups,
        COUNT(DISTINCT s.sub_id) AS paid_subs,
        ROUND(COUNT(DISTINCT s.sub_id) * 100.0 / COUNT(DISTINCT u.user_id), 1) AS conv_pct,
        SUM(COALESCE(s.mrr_usd, 0)) AS gross_mrr_added
    FROM users u
    LEFT JOIN subscriptions s ON u.user_id = s.user_id
    GROUP BY u.signup_month
)
SELECT 
    signup_month,
    signups,
    paid_subs,
    conv_pct,
    gross_mrr_added,
    LAG(gross_mrr_added) OVER (ORDER BY signup_month) AS prev_month_mrr,
    ROUND((gross_mrr_added - LAG(gross_mrr_added) OVER (ORDER BY signup_month)) * 100.0 / 
          NULLIF(LAG(gross_mrr_added) OVER (ORDER BY signup_month), 0), 1) AS mom_mrr_growth_pct
FROM monthly_metrics
ORDER BY signup_month;

-- Q5: Enterprise vs. Startup Segment Profitability & Churn Risk
SELECT 
    u.company_size,
    COUNT(DISTINCT s.sub_id) AS paid_customers,
    ROUND(AVG(s.mrr_usd), 2) AS avg_arpu_usd,
    SUM(CASE WHEN s.is_churned = 0 THEN s.mrr_usd ELSE 0 END) AS retained_mrr_usd,
    SUM(CASE WHEN s.is_churned = 1 THEN s.mrr_usd ELSE 0 END) AS churned_mrr_lost_usd,
    ROUND(AVG(s.is_churned) * 100, 1) AS segment_churn_pct
FROM users u
JOIN subscriptions s ON u.user_id = s.user_id
GROUP BY u.company_size
ORDER BY retained_mrr_usd DESC;

-- Q6: Root-Cause Pareto Analysis of Churned MRR Lost
SELECT 
    churn_reason,
    COUNT(*) AS churned_accounts,
    SUM(mrr_usd) AS mrr_lost_usd,
    ROUND(SUM(mrr_usd) * 100.0 / SUM(SUM(mrr_usd)) OVER (), 1) AS pct_of_lost_mrr
FROM subscriptions
WHERE is_churned = 1
GROUP BY churn_reason
ORDER BY mrr_lost_usd DESC;