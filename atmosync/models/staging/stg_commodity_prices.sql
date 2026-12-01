WITH source_data AS (

    SELECT *
    FROM {{ source('atmosync_raw', 'COMMODITY_PRICES') }}

),

cleaned_data AS (

    SELECT
        INITCAP(TRIM(COMMODITY_ID)) AS commodity_id,

        TRIM(
            REGEXP_REPLACE(
                MARKET_NAME,
                '\\s+MARKETS?$',
                '',
                1,
                0,
                'i'
            )
        ) AS market_name,

        PRICE AS price,
        CURRENCY AS currency,
        UNIT AS unit,
        PRICE_TIMESTAMP AS price_timestamp,
        INGESTED_AT AS ingested_at

    FROM source_data

    WHERE COMMODITY_ID IS NOT NULL
      AND MARKET_NAME IS NOT NULL
      AND PRICE IS NOT NULL
      AND PRICE > 0
      AND PRICE_TIMESTAMP IS NOT NULL

)

SELECT *
FROM cleaned_data