{{
  config(
    materialized='table'
  )
}}

WITH patients AS (
    SELECT * FROM {{ ref('stg_patients') }}
),

conditions_agg AS (
    SELECT * FROM {{ ref('int_patient_conditions_agg') }}
),

encounter_stats AS (
    SELECT 
        patient_id,
        COUNT(*) AS total_encounters,
        COUNT(DISTINCT CASE WHEN encounter_class = 'inpatient' THEN encounter_id END) AS total_inpatient_encounters,
        COUNT(DISTINCT CASE WHEN encounter_class = 'emergency' THEN encounter_id END) AS total_emergency_encounters,
        SUM(total_cost) AS lifetime_healthcare_cost,
        SUM(patient_out_of_pocket) AS lifetime_out_of_pocket,
        MAX(encounter_start) AS last_encounter_date,
        MIN(encounter_start) AS first_encounter_date
    FROM {{ ref('stg_encounters') }}
    GROUP BY patient_id
)

SELECT
    -- Patient dimension key
    p.patient_id,
    
    -- Demographics
    p.first_name,
    p.middle_name,
    p.last_name,
    p.birth_date,
    p.age,
    p.gender,
    p.race,
    p.ethnicity,
    p.marital_status,
    
    -- Location
    p.address,
    p.city,
    p.state,
    p.zip_code,
    p.latitude,
    p.longitude,
    
    -- Socioeconomic
    p.annual_income,
    p.total_healthcare_expenses,
    p.total_healthcare_coverage,
    
    -- Health status
    p.is_alive,
    p.death_date,
    
    -- Condition summary
    COALESCE(ca.total_conditions, 0) AS total_conditions,
    COALESCE(ca.active_conditions, 0) AS active_conditions,
    COALESCE(ca.has_diabetes, 0) AS has_diabetes,
    COALESCE(ca.has_hypertension, 0) AS has_hypertension,
    COALESCE(ca.has_heart_disease, 0) AS has_heart_disease,
    COALESCE(ca.has_cancer, 0) AS has_cancer,
    COALESCE(ca.has_respiratory_disease, 0) AS has_respiratory_disease,
    COALESCE(ca.chronic_disease_count, 0) AS chronic_disease_count,
    COALESCE(ca.risk_category, 'low_risk') AS risk_category,
    
    -- Encounter summary
    COALESCE(es.total_encounters, 0) AS total_encounters,
    COALESCE(es.total_inpatient_encounters, 0) AS total_inpatient_encounters,
    COALESCE(es.total_emergency_encounters, 0) AS total_emergency_encounters,
    COALESCE(es.lifetime_healthcare_cost, 0) AS lifetime_healthcare_cost,
    COALESCE(es.lifetime_out_of_pocket, 0) AS lifetime_out_of_pocket,
    es.last_encounter_date,
    es.first_encounter_date,
    
    -- Metadata
    CURRENT_TIMESTAMP() AS updated_at

FROM patients p
LEFT JOIN conditions_agg ca ON p.patient_id = ca.patient_id
LEFT JOIN encounter_stats es ON p.patient_id = es.patient_id