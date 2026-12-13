# SaaS Product Funnel, Feature Adoption & Churn Analysis

![Python](https://img.shields.io/badge/Python-Pandas%20%7C%20Seaborn-blue)
![MySQL](https://img.shields.io/badge/Database-MySQL-orange)
![Power BI](https://img.shields.io/badge/BI-Power%20BI%20%26%20DAX-yellow)

## 1. Executive Summary & Business Problem
B2B SaaS growth depends on efficiently converting trial signups into paying subscribers while minimizing monthly recurring revenue (MRR) churn. This end-to-end analytics project evaluates **4,000 user signups**, **18,000 product feature events**, and **1,310 paid subscriptions** across a 6-month lifecycle to identify key conversion drivers, high-ROI acquisition channels, and root causes of churn.

**Core Analytical Objectives:**
- Quantify conversion drop-offs across the user lifecycle (`Signup → Onboarding → Paid Conversion → Active Retention`).
- Measure the impact of onboarding completion and product feature adoption on paid conversion and retention.
- Analyze Monthly Recurring Revenue (`Active Net MRR`) and churn risk across acquisition channels, pricing tiers, and customer company sizes.

---

## 2. Data Architecture (Star Schema)
The relational data model links user acquisition metadata with behavioral feature logs and subscription billing records via `user_id`:
- **`clean_users` (Dimension Table — 4,000 records):** `user_id`, `signup_date`, `signup_month`, `acquisition_channel`, `company_size`, `country`, `completed_onboarding`.
- **`clean_feature_events` (Fact Table — 18,000 records):** `event_id`, `user_id`, `event_date`, `feature_name`, `session_duration_mins`.
- **`clean_subscriptions` (Fact Table — 1,310 records):** `sub_id`, `user_id`, `plan_name`, `mrr_usd`, `sub_start_date`, `is_churned`, `churn_reason`.

---

## 3. Tech Stack & Implementation Workflow
1. **Python (Data Cleaning & Exploratory Data Analysis):**
   - Imputed missing `acquisition_channel` tags, deduplicated 18,000+ behavioral event logs, and engineered monthly cohort attributes using `Pandas` and `NumPy`.
   - Generated a 4-panel visual EDA report (`saas_eda_insights.png`) using `Matplotlib` and `Seaborn` highlighting funnel conversion rates, onboarding lift, and plan-level churn.
2. **MySQL (Relational Modeling & Business Queries):**
   - Designed normalized tables with primary/foreign key constraints and bulk-loaded cleaned datasets (`LOAD DATA LOCAL INFILE`).
   - Authored analytical SQL queries using **CTEs**, **Window Functions (`LAG`, `OVER`)**, and multi-table joins to evaluate channel ROI, feature-level retention, MoM MRR growth, and churn Pareto drivers.
3. **Power BI & DAX (Executive Dashboard):**
   - Built an interactive KPI and funnel dashboard tracking **Total Signups (4,000)**, **Onboarding Rate (68.0%)**, **Paid Conversion Rate (32.8%)**, **Active Net MRR ($76,438)**, and **Churn Rate (24%)** with dynamic channel, company size, and plan slicers.

---

## 4. Key Analytical Findings & Business Recommendations
- **Onboarding Drives 3.5x Higher Conversion:** Users who completed onboarding converted to paid plans at **~42%**, compared to only **~12%** among users who skipped onboarding. *Recommendation:* Introduce interactive in-app onboarding checklists and automated Day-2 email nudges.
- **Channel ROI Concentration:** **Organic Search** and **LinkedIn Ads** generated the highest Active Net MRR, whereas untracked/direct channels lagged in conversion quality. *Recommendation:* Reallocate paid acquisition budget toward high-intent LinkedIn and organic search funnels.
- **Enterprise Stability vs. Startup Churn:** While `1–10 (Startup)` accounts contributed the highest volume of MRR, they also exhibited the highest churn rate (~25%+), whereas `250+ (Enterprise)` accounts maintained the lowest churn (~21%).
- **Churn Root Causes:** Revenue loss (**$14.64K Churned MRR**) was evenly split across *Switched Competitor (29.1%)*, *Low Team Adoption (24.9%)*, *Too Expensive (24.1%)*, and *Missing Key Feature (21.9%)*. *Recommendation:* Trigger customer success interventions when team invite events remain at zero after 14 days.

---

## 5. Visual Previews

### Power BI SaaS Growth & Churn Dashboard
![SaaS Power BI Dashboard](saas_dashboard_preview.png)

### Python Exploratory Data Analysis (EDA)
![SaaS Python EDA](saas_eda_insights.png)

---

## 6. Repository Structure
```text
SaaS-Product-Funnel-Churn-Analytics/
├── 01_saas_funnel_eda.ipynb              # Python data cleaning & EDA notebook
├── saas_analysis_queries.sql             # MySQL schema & 6 business queries
├── SaaS_Growth_And_Churn_Dashboard.pbix  # Interactive Power BI report
├── clean_users.csv                       # Cleaned user acquisition dataset
├── clean_feature_events.csv              # Cleaned product usage logs
├── clean_subscriptions.csv               # Cleaned subscription & churn records
├── saas_dashboard_preview.png            # Power BI dashboard screenshot
├── saas_eda_insights.png                 # Python 4-panel EDA visual
└── README.md                             # Project documentation
