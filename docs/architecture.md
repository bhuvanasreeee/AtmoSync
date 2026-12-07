# AtmoSync – System Architecture

## 1. Project Overview

AtmoSync – Micro-Climate Arbitrage Analytics is a data analytics project designed to monitor cold-chain container conditions and analyse potential spoilage risks and alternative market opportunities.

The system processes sensor readings, stores and transforms data, and presents analytical insights through an Apache Superset dashboard.

## 2. Technology Stack

| Technology | Purpose |
|---|---|
| Python | IoT sensor data simulation |
| Apache Kafka | Event streaming |
| Snowflake | Cloud data storage and warehousing |
| dbt Core | Data transformation and testing |
| SQL | Data modelling and analytical calculations |
| Apache Superset | Data visualization and dashboard |
| PowerShell and Batch | Automated dbt execution and notification logging |
| Windows Task Scheduler | Daily scheduled execution |
| Git and GitHub | Version control and project management |

## 3. System Architecture and Data Flow

The AtmoSync system follows a data processing pipeline:

1. **IoT Data Simulation:** Python generates simulated container sensor readings, including container ID, timestamp, temperature, humidity and vibration.
2. **Local Data Storage:** Sensor readings are stored in JSONL format for local persistence.
3. **Event Streaming:** Apache Kafka provides the event-streaming layer for container sensor events.
4. **Data Warehouse:** Snowflake stores raw sensor readings and commodity pricing information.
5. **Data Transformation:** dbt transforms raw data into staging and intermediate models.
6. **Data Quality Testing:** dbt tests validate important fields and data quality.
7. **Analytics:** Intermediate models calculate container spoilage risk and estimated arbitrage opportunities.
8. **Visualization:** Apache Superset presents the analytical results through an interactive dashboard.

## 4. Snowflake and dbt Data Models

The Snowflake database used by the project is `ATMOSYNC_DB`, with the `RAW` schema used for the project models and data.

The dbt project contains the following model groups:

### Staging Models
- `stg_sensor_readings`
- `stg_commodity_prices`

These models prepare raw sensor and commodity pricing data for further processing.

### Intermediate Models
- `int_container_spoilage_risk`
- `int_sensor_readings_with_routes`
- `int_spoilage_arbitrage`

These models combine sensor readings, route information, commodity assumptions and market prices to produce analytical results.

### Seed Data
- `commodity_spoilage_assumptions`
- `container_routes`
- `market_distances`

These seed files provide supporting project data.

## 5. Analytics Dashboard

The Apache Superset dashboard is titled **AtmoSync - Micro-Climate Analytics Dashboard**.

It contains seven visualizations:

1. Container Temperature Monitoring
2. Container Humidity Monitoring
3. Container Vibration Monitoring
4. At-Risk Container Monitoring
5. Spoilage Trend Analysis
6. Arbitrage Opportunities and Rerouting
7. Estimated Net Arbitrage by Alternative Market

The dashboard helps monitor container conditions, identify potential spoilage risks and evaluate alternative market opportunities.

## 6. Automated dbt Execution

A batch script named `run_dbt.bat` executes the staging and intermediate dbt models.

A PowerShell script named `notify_dbt.ps1` records execution status, timestamps and notification details in:

`logs/notification.log`

Windows Task Scheduler is configured to run the automation daily at 9:30 PM.

Email and Slack delivery are not currently configured. Notifications are recorded locally.

## 7. Testing and Verification

The following verification activities have been completed:

- Verified the dbt connection to Snowflake.
- Successfully compiled the staging and intermediate models.
- Successfully executed the dbt models in Snowflake.
- Executed all 12 dbt data tests successfully.
- Completed a full dbt build successfully.
- Verified all 22 build operations passed with zero errors.
- Verified that all seven dashboard visualizations are visible.
- Tested automated dbt execution and local success/failure notification logging.

## 8. Conclusion

AtmoSync integrates Python-based sensor simulation, event streaming, Snowflake data warehousing, dbt transformations and Apache Superset visualization.

The project provides an analytical workflow for monitoring cold-chain conditions, assessing spoilage risks and evaluating potential market arbitrage opportunities.