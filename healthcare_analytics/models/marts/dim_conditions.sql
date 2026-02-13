{{
  config(
    materialized='table'
  )
}}

WITH conditions AS (
    SELECT DISTINCT
        condition_code,
        condition_description
    FROM {{ ref('stg_conditions') }}
),

condition_stats AS (
    SELECT 
        condition_code,
        COUNT(DISTINCT patient_id) AS patient_count,
        AVG(condition_duration_days) AS avg_duration_days,
        SUM(CASE WHEN is_active THEN 1 ELSE 0 END) AS active_case_count
    FROM {{ ref('stg_conditions') }}
    GROUP BY condition_code
)

SELECT
    c.condition_code,
    c.condition_description,
    
    -- Category (simplified)
    CASE 
        WHEN c.condition_description ILIKE '%diabetes%' THEN 'Endocrine'
        WHEN c.condition_description ILIKE '%hypertension%' OR c.condition_description ILIKE '%heart%' THEN 'Cardiovascular'
        WHEN c.condition_description ILIKE '%cancer%' OR c.condition_description ILIKE '%tumor%' THEN 'Oncology'
        WHEN c.condition_description ILIKE '%asthma%' OR c.condition_description ILIKE '%copd%' THEN 'Respiratory'
        WHEN c.condition_description ILIKE '%depression%' OR c.condition_description ILIKE '%anxiety%' THEN 'Mental Health'
        ELSE 'Other'
    END AS condition_category,
    
    -- Is chronic?
    CASE 
        WHEN c.condition_description ILIKE '%diabetes%' 
             OR c.condition_description ILIKE '%hypertension%'
             OR c.condition_description ILIKE '%heart%'
             OR c.condition_description ILIKE '%cancer%'
             OR c.condition_description ILIKE '%asthma%'
             OR c.condition_description ILIKE '%copd%'
        THEN TRUE
        ELSE FALSE
    END AS is_chronic,
    
    -- Stats
    cs.patient_count,
    cs.avg_duration_days,
    cs.active_case_count,
    
    -- Metadata
    CURRENT_TIMESTAMP() AS updated_at

FROM conditions c
LEFT JOIN condition_stats cs ON c.condition_code = cs.condition_code