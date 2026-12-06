WITH latest_sensor_readings AS (

    SELECT
        container_id,
        reading_timestamp,
        temperature_c,
        humidity_percent,
        vibration_level,
        ingested_at

    FROM {{ ref('stg_sensor_readings') }}

    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY container_id
        ORDER BY reading_timestamp DESC, ingested_at DESC
    ) = 1

),

container_routes AS (

    SELECT
        container_id,
        origin,
        destination,
        route_name,
        commodity

    FROM {{ ref('container_routes') }}

),

spoilage_assumptions AS (

    SELECT
        commodity,
        reference_temp_c,
        reference_humidity_percent,
        base_quality_window_hours,
        temp_penalty_hours_per_c,
        humidity_penalty_hours_per_percent

    FROM {{ ref('commodity_spoilage_assumptions') }}

),

combined_data AS (

    SELECT
        sensor.container_id,
        sensor.reading_timestamp,
        sensor.temperature_c,
        sensor.humidity_percent,
        sensor.vibration_level,
        routes.origin,
        routes.destination,
        routes.route_name,
        routes.commodity,
        assumptions.reference_temp_c,
        assumptions.reference_humidity_percent,
        assumptions.base_quality_window_hours,
        assumptions.temp_penalty_hours_per_c,
        assumptions.humidity_penalty_hours_per_percent

    FROM latest_sensor_readings AS sensor

    LEFT JOIN container_routes AS routes
        ON sensor.container_id = routes.container_id

    LEFT JOIN spoilage_assumptions AS assumptions
        ON LOWER(TRIM(routes.commodity)) =
           LOWER(TRIM(assumptions.commodity))

)

SELECT
    *,
    CASE
        WHEN commodity IS NULL
        OR reference_temp_c IS NULL
        OR reference_humidity_percent IS NULL
    THEN 'UNMAPPED_COMMODITY'
    ELSE 'MAPPED'
    END AS data_quality_status,
    
    CASE
        WHEN temperature_c > reference_temp_c
        THEN temperature_c - reference_temp_c
        ELSE 0
    END AS temperature_excess_c,

    CASE
        WHEN humidity_percent > reference_humidity_percent
        THEN humidity_percent - reference_humidity_percent
        ELSE 0
    END AS humidity_excess_percent,

    CASE
        WHEN reference_temp_c IS NULL
          OR reference_humidity_percent IS NULL
        THEN NULL
        ELSE GREATEST(
            0,
            base_quality_window_hours
            - (
                GREATEST(temperature_c - reference_temp_c, 0)
                * temp_penalty_hours_per_c
              )
            - (
                GREATEST(humidity_percent - reference_humidity_percent, 0)
                * humidity_penalty_hours_per_percent
              )
        )
    END AS estimated_remaining_quality_hours

FROM combined_data