{{
  config(
    materialized='view'
  )
}}

SELECT
    Id AS patient_id,
    BIRTHDATE AS birth_date,
    DEATHDATE AS death_date,
    SSN AS ssn,
    DRIVERS AS drivers_license,
    PASSPORT AS passport_number,
    PREFIX,
    FIRST AS first_name,
    MIDDLE AS middle_name,
    LAST AS last_name,
    SUFFIX,
    MAIDEN AS maiden_name,
    MARITAL AS marital_status,
    RACE,
    ETHNICITY,
    GENDER,
    BIRTHPLACE AS birth_place,
    ADDRESS,
    CITY,
    STATE,
    COUNTY,
    FIPS,
    ZIP AS zip_code,
    LAT AS latitude,
    LON AS longitude,
    HEALTHCARE_EXPENSES AS total_healthcare_expenses,
    HEALTHCARE_COVERAGE AS total_healthcare_coverage,
    INCOME AS annual_income,
    
    -- Derived fields
    DATEDIFF('year', BIRTHDATE, COALESCE(DEATHDATE, CURRENT_DATE())) AS age,
    CASE WHEN DEATHDATE IS NULL THEN TRUE ELSE FALSE END AS is_alive,
    
    -- Metadata
    CURRENT_TIMESTAMP() AS loaded_at
    
FROM {{ source('raw', 'patients') }}