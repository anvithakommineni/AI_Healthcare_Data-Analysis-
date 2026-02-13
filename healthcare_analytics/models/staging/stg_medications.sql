{{
  config(
    materialized='view'
  )
}}

SELECT
    PATIENT AS patient_id,
    PAYER AS payer_id,
    ENCOUNTER AS encounter_id,
    "START" AS medication_start,
    "STOP" AS medication_stop,
    CODE AS medication_code,
    DESCRIPTION AS medication_description,
    BASE_COST AS base_cost,
    PAYER_COVERAGE AS payer_coverage,
    DISPENSES AS dispense_count,
    TOTALCOST AS total_cost,
    REASONCODE AS reason_code,
    REASONDESCRIPTION AS reason_description,
    
    -- Derived fields
    CASE WHEN "STOP" IS NULL THEN TRUE ELSE FALSE END AS is_active,
    DATEDIFF('day', "START", COALESCE("STOP", CURRENT_DATE())) AS medication_duration_days,
    TOTALCOST - PAYER_COVERAGE AS patient_out_of_pocket,
    
    -- Metadata
    CURRENT_TIMESTAMP() AS loaded_at
    
FROM {{ source('raw', 'medications') }}