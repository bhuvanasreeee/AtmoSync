WITH source_data AS (

    SELECT *
    FROM {{ source('atmosync_raw', 'SENSOR_READINGS') }}

),

cleaned_data AS (

    SELECT
        TRIM(CONTAINER_ID) AS container_id,
        READING_TIMESTAMP AS reading_timestamp,
        TEMPERATURE_C AS temperature_c,
        HUMIDITY_PERCENT AS humidity_percent,
        VIBRATION_LEVEL AS vibration_level,
        INGESTED_AT AS ingested_at

    FROM source_data
    WHERE CONTAINER_ID IS NOT NULL
      AND READING_TIMESTAMP IS NOT NULL

)

SELECT *
FROM cleaned_data