WITH sensor_data AS (

    SELECT *
    FROM {{ ref('stg_sensor_readings') }}

),

route_data AS (

    SELECT *
    FROM {{ ref('container_routes') }}

)

SELECT
    sensor_data.container_id,
    sensor_data.reading_timestamp,
    sensor_data.temperature_c,
    sensor_data.humidity_percent,
    sensor_data.vibration_level,
    sensor_data.ingested_at,
    route_data.origin,
    route_data.destination,
    route_data.route_name,
    route_data.commodity

FROM sensor_data

LEFT JOIN route_data
    ON sensor_data.container_id = route_data.container_id