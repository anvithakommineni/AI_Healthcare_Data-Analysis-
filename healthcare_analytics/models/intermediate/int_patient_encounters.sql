{{
  config(
    materialized='view'
  )
}}

WITH encounters AS (
    SELECT * FROM {{ ref('stg_encounters') }}
),

patients AS (
    SELECT * FROM {{ ref('stg_patients') }}
)

SELECT
    -- Encounter info
    e.encounter_id,
    e.encounter_start,
    e.encounter_stop,
    e.encounter_class,
    e.encounter_description,
    e.total_cost,
    e.payer_coverage,
    e.patient_out_of_pocket,
    e.encounter_duration_hours,
    
    -- Patient info
    p.patient_id,
    p.first_name,
    p.middle_name,
    p.last_name,
    p.birth_date,
    p.age,
    p.gender,
    p.race,
    p.ethnicity,
    p.city,
    p.state,
    p.zip_code,
    p.annual_income,
    p.is_alive,
    
    -- Derived metrics
    CASE 
        WHEN e.encounter_class = 'inpatient' THEN 1 
        ELSE 0 
    END AS is_inpatient,
    
    CASE 
        WHEN e.encounter_class = 'emergency' THEN 1 
        ELSE 0 
    END AS is_emergency,
    
    CASE 
        WHEN e.patient_out_of_pocket > 1000 THEN 'high'
        WHEN e.patient_out_of_pocket > 100 THEN 'medium'
        ELSE 'low'
    END AS cost_burden_category

FROM encounters e
INNER JOIN patients p ON e.patient_id = p.patient_id