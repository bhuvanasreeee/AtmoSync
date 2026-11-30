-- AtmoSync: Spoilage Arbitrage Analytics
-- Compares alternative-market prices, travel time and transport costs.
-- All market and shipment values are illustrative demo assumptions.

WITH spoilage_data AS (

    SELECT
        container_id,
        commodity,
        origin,
        estimated_remaining_quality_hours,
        data_quality_status

    FROM {{ ref('int_container_spoilage_risk') }}

),

market_options AS (

    SELECT
        origin_market,
        alternative_market,
        distance_km,
        estimated_travel_hours,
        transport_cost_inr

    FROM {{ ref('market_distances') }}

),

ranked_prices AS (

    SELECT
        LOWER(TRIM(commodity_id)) AS commodity_key,
        LOWER(TRIM(market_name)) AS market_key,
        price,
        currency,
        unit,
        price_timestamp,
        ingested_at,

        ROW_NUMBER() OVER (
            PARTITION BY
                LOWER(TRIM(commodity_id)),
                LOWER(TRIM(market_name))
            ORDER BY price_timestamp DESC, ingested_at DESC
        ) AS price_rank

    FROM {{ ref('stg_commodity_prices') }}

),

latest_prices AS (

    SELECT
        commodity_key,
        market_key,
        price,
        currency,
        unit

    FROM ranked_prices
    WHERE price_rank = 1

),

price_comparison AS (

    SELECT
        spoilage.container_id,
        spoilage.commodity,
        spoilage.origin,
        spoilage.estimated_remaining_quality_hours,
        spoilage.data_quality_status,

        options.alternative_market,
        options.distance_km,
        options.estimated_travel_hours,
        options.transport_cost_inr,

        origin_price.price AS origin_price_per_kg,
        alternative_price.price AS alternative_price_per_kg,

        origin_price.currency,
        origin_price.unit,

        100 AS assumed_shipment_quantity_kg

    FROM spoilage_data AS spoilage

    INNER JOIN market_options AS options
        ON LOWER(TRIM(spoilage.origin)) =
           LOWER(TRIM(options.origin_market))

    LEFT JOIN latest_prices AS origin_price
        ON LOWER(TRIM(spoilage.commodity)) =
           origin_price.commodity_key
       AND LOWER(TRIM(options.origin_market)) =
           origin_price.market_key

    LEFT JOIN latest_prices AS alternative_price
        ON LOWER(TRIM(spoilage.commodity)) =
           alternative_price.commodity_key
       AND LOWER(TRIM(options.alternative_market)) =
           alternative_price.market_key
       AND origin_price.currency = alternative_price.currency
       AND origin_price.unit = alternative_price.unit

),

arbitrage_calculations AS (

    SELECT
        *,

        CASE
            WHEN data_quality_status != 'MAPPED'
                THEN 'UNMAPPED_COMMODITY'
            WHEN origin_price_per_kg IS NULL
              OR alternative_price_per_kg IS NULL
                THEN 'PRICE_DATA_UNAVAILABLE'
            ELSE 'PRICE_DATA_AVAILABLE'
        END AS price_data_status,

        CASE
            WHEN estimated_remaining_quality_hours IS NULL
              OR estimated_travel_hours IS NULL
                THEN 'UNKNOWN'
            WHEN estimated_travel_hours
                 <= estimated_remaining_quality_hours
                THEN 'FEASIBLE'
            ELSE 'NOT_FEASIBLE'
        END AS travel_feasibility,

        CASE
            WHEN origin_price_per_kg IS NOT NULL
             AND alternative_price_per_kg IS NOT NULL
            THEN alternative_price_per_kg - origin_price_per_kg
            ELSE NULL
        END AS price_difference_per_kg,

        CASE
            WHEN origin_price_per_kg IS NOT NULL
             AND alternative_price_per_kg IS NOT NULL
            THEN
                (alternative_price_per_kg - origin_price_per_kg)
                * assumed_shipment_quantity_kg
            ELSE NULL
        END AS estimated_gross_revenue_difference

    FROM price_comparison

)

SELECT
    *,

    CASE
        WHEN estimated_gross_revenue_difference IS NOT NULL
        THEN estimated_gross_revenue_difference - transport_cost_inr
        ELSE NULL
    END AS estimated_net_arbitrage_margin_inr,

    CASE
        WHEN data_quality_status != 'MAPPED'
            THEN 'INSUFFICIENT_COMMODITY_DATA'

        WHEN origin_price_per_kg IS NULL
          OR alternative_price_per_kg IS NULL
            THEN 'INSUFFICIENT_PRICE_DATA'

        WHEN estimated_remaining_quality_hours IS NULL
          OR estimated_travel_hours IS NULL
            THEN 'INSUFFICIENT_TRAVEL_DATA'

        WHEN travel_feasibility = 'NOT_FEASIBLE'
            THEN 'REROUTE_NOT_FEASIBLE'

        WHEN estimated_gross_revenue_difference
             <= transport_cost_inr
            THEN 'NOT_PROFITABLE'

        ELSE 'REROUTE_OPPORTUNITY'
    END AS arbitrage_recommendation

FROM arbitrage_calculations