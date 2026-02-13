{{
  config(
    materialized='view'
  )
}}

SELECT
    Id AS encounter_id,
    "START" AS encounter_start,
    "STOP" AS encounter_stop,
    PATIENT AS patient_id,
    ORGANIZATION AS organization_id,
    PROVIDER AS provider_id,
    PAYER AS payer_id,
    ENCOUNTERCLASS AS encounter_class,
    CODE AS encounter_code,
    DESCRIPTION AS encounter_description,
    BASE_ENCOUNTER_COST AS base_cost,
    TOTAL_CLAIM_COST AS total_cost,
    PAYER_COVERAGE AS payer_coverage,
    REASONCODE AS reason_code,
    REASONDESCRIPTION AS reason_description,
    
    -- Derived fields
    DATEDIFF('hour', "START", "STOP") AS encounter_duration_hours,
    TOTAL_CLAIM_COST - PAYER_COVERAGE AS patient_out_of_pocket,
    
    -- Metadata
    CURRENT_TIMESTAMP() AS loaded_at
    
FROM {{ source('raw', 'encounters') }}