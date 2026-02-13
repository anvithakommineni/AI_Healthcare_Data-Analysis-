{{
  config(
    materialized='view'
  )
}}

SELECT
    "DATE" AS observation_date,
    PATIENT AS patient_id,
    ENCOUNTER AS encounter_id,
    CATEGORY AS observation_category,
    CODE AS observation_code,
    DESCRIPTION AS observation_description,
    VALUE AS observation_value,
    UNITS AS observation_units,
    TYPE AS observation_type,
    
    -- Try to cast value to numeric for analysis
    TRY_CAST(VALUE AS FLOAT) AS observation_value_numeric,
    
    -- Metadata
    CURRENT_TIMESTAMP() AS loaded_at
    
FROM {{ source('raw', 'observations') }}