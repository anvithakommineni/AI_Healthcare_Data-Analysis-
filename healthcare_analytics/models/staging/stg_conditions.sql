{{
  config(
    materialized='view'
  )
}}

SELECT
    PATIENT AS patient_id,
    ENCOUNTER AS encounter_id,
    "START" AS condition_start,
    "STOP" AS condition_stop,
    CODE AS condition_code,
    DESCRIPTION AS condition_description,
    
    -- Derived fields
    CASE WHEN "STOP" IS NULL THEN TRUE ELSE FALSE END AS is_active,
    DATEDIFF('day', "START", COALESCE("STOP", CURRENT_DATE())) AS condition_duration_days,
    
    -- Metadata
    CURRENT_TIMESTAMP() AS loaded_at
    
FROM {{ source('raw', 'conditions') }}