{{
  config(
    materialized='view'
  )
}}

WITH conditions AS (
    SELECT * FROM {{ ref('stg_conditions') }}
),

patients AS (
    SELECT * FROM {{ ref('stg_patients') }}
)

SELECT
    p.patient_id,
    p.first_name,
    p.last_name,
    p.age,
    p.gender,
    
    -- Condition counts
    COUNT(DISTINCT c.condition_code) AS total_conditions,
    COUNT(DISTINCT CASE WHEN c.is_active THEN c.condition_code END) AS active_conditions,
    
    -- Chronic disease flags (common high-risk conditions)
    MAX(CASE WHEN c.condition_description ILIKE '%diabetes%' THEN 1 ELSE 0 END) AS has_diabetes,
    MAX(CASE WHEN c.condition_description ILIKE '%hypertension%' THEN 1 ELSE 0 END) AS has_hypertension,
    MAX(CASE WHEN c.condition_description ILIKE '%heart%' THEN 1 ELSE 0 END) AS has_heart_disease,
    MAX(CASE WHEN c.condition_description ILIKE '%cancer%' THEN 1 ELSE 0 END) AS has_cancer,
    MAX(CASE WHEN c.condition_description ILIKE '%asthma%' OR c.condition_description ILIKE '%copd%' THEN 1 ELSE 0 END) AS has_respiratory_disease,
    
    -- Risk score (simple version - sum of chronic conditions)
    (
        MAX(CASE WHEN c.condition_description ILIKE '%diabetes%' THEN 1 ELSE 0 END) +
        MAX(CASE WHEN c.condition_description ILIKE '%hypertension%' THEN 1 ELSE 0 END) +
        MAX(CASE WHEN c.condition_description ILIKE '%heart%' THEN 1 ELSE 0 END) +
        MAX(CASE WHEN c.condition_description ILIKE '%cancer%' THEN 1 ELSE 0 END) +
        MAX(CASE WHEN c.condition_description ILIKE '%asthma%' OR c.condition_description ILIKE '%copd%' THEN 1 ELSE 0 END)
    ) AS chronic_disease_count,
    
    -- Risk category
    CASE 
        WHEN (
            MAX(CASE WHEN c.condition_description ILIKE '%diabetes%' THEN 1 ELSE 0 END) +
            MAX(CASE WHEN c.condition_description ILIKE '%hypertension%' THEN 1 ELSE 0 END) +
            MAX(CASE WHEN c.condition_description ILIKE '%heart%' THEN 1 ELSE 0 END) +
            MAX(CASE WHEN c.condition_description ILIKE '%cancer%' THEN 1 ELSE 0 END) +
            MAX(CASE WHEN c.condition_description ILIKE '%asthma%' OR c.condition_description ILIKE '%copd%' THEN 1 ELSE 0 END)
        ) >= 3 THEN 'high_risk'
        WHEN (
            MAX(CASE WHEN c.condition_description ILIKE '%diabetes%' THEN 1 ELSE 0 END) +
            MAX(CASE WHEN c.condition_description ILIKE '%hypertension%' THEN 1 ELSE 0 END) +
            MAX(CASE WHEN c.condition_description ILIKE '%heart%' THEN 1 ELSE 0 END) +
            MAX(CASE WHEN c.condition_description ILIKE '%cancer%' THEN 1 ELSE 0 END) +
            MAX(CASE WHEN c.condition_description ILIKE '%asthma%' OR c.condition_description ILIKE '%copd%' THEN 1 ELSE 0 END)
        ) >= 1 THEN 'medium_risk'
        ELSE 'low_risk'
    END AS risk_category

FROM patients p
LEFT JOIN conditions c ON p.patient_id = c.patient_id
GROUP BY 
    p.patient_id,
    p.first_name,
    p.last_name,
    p.age,
    p.gender