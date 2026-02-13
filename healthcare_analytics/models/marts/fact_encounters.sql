{{
  config(
    materialized='table'
  )
}}

WITH patient_encounters AS (
    SELECT * FROM {{ ref('int_patient_encounters') }}
),

readmissions AS (
    SELECT * FROM {{ ref('int_readmissions') }}
)

SELECT
    -- Fact key
    pe.encounter_id,
    
    -- Dimension foreign keys
    pe.patient_id,
    
    -- Encounter details
    pe.encounter_start,
    pe.encounter_stop,
    pe.encounter_class,
    pe.encounter_description,
    pe.encounter_duration_hours,
    
    -- Costs (metrics)
    pe.total_cost,
    pe.payer_coverage,
    pe.patient_out_of_pocket,
    pe.cost_burden_category,
    
    -- Flags
    pe.is_inpatient,
    pe.is_emergency,
    
    -- Readmission info
    COALESCE(r.is_30day_readmission, 0) AS is_30day_readmission,
    r.days_since_last_encounter,
    r.readmission_timeframe,
    
    -- Patient context (denormalized for performance)
    pe.age AS patient_age_at_encounter,
    pe.gender AS patient_gender,
    pe.state AS patient_state,
    
    -- Metadata
    CURRENT_TIMESTAMP() AS updated_at

FROM patient_encounters pe
LEFT JOIN readmissions r ON pe.encounter_id = r.encounter_id