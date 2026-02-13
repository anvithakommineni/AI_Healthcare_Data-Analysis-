{{
  config(
    materialized='view'
  )
}}

WITH encounters AS (
    SELECT * FROM {{ ref('stg_encounters') }}
),

-- Get all inpatient encounters
inpatient_encounters AS (
    SELECT 
        *,
        LAG(encounter_start) OVER (PARTITION BY patient_id ORDER BY encounter_start) AS previous_encounter_start,
        LAG(encounter_stop) OVER (PARTITION BY patient_id ORDER BY encounter_start) AS previous_encounter_stop
    FROM encounters
    WHERE encounter_class = 'inpatient'
)

SELECT
    encounter_id,
    patient_id,
    encounter_start,
    encounter_stop,
    previous_encounter_start,
    previous_encounter_stop,
    
    -- Days since last encounter
    DATEDIFF('day', previous_encounter_stop, encounter_start) AS days_since_last_encounter,
    
    -- Is this a readmission within 30 days?
    CASE 
        WHEN DATEDIFF('day', previous_encounter_stop, encounter_start) <= 30 
        AND previous_encounter_stop IS NOT NULL
        THEN 1 
        ELSE 0 
    END AS is_30day_readmission,
    
    -- Readmission timeframe
    CASE 
        WHEN DATEDIFF('day', previous_encounter_stop, encounter_start) <= 7 THEN '0-7 days'
        WHEN DATEDIFF('day', previous_encounter_stop, encounter_start) <= 30 THEN '8-30 days'
        WHEN DATEDIFF('day', previous_encounter_stop, encounter_start) <= 90 THEN '31-90 days'
        ELSE '90+ days'
    END AS readmission_timeframe

FROM inpatient_encounters