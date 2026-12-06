AtmoSync

AtmoSync is a data analytics project that monitors environmental conditions during the transportation of perishable goods. It analyzes temperature, humidity, and vibration data to identify spoilage risks and explore rerouting opportunities. Using Python, Kafka, Snowflake, dbt, SQL, and Superset, it transforms data into insights and visual dashboards.

Current Development: Python IoT Simulator

The Python IoT simulator generates simulated sensor readings for multiple containers.

Sensor Parameters

- Container ID
- Timestamp
- Temperature (°C)
- Humidity (%)
- Vibration level

Project Structure

AtmoSync/
├── data/
│   └── sensor_readings.jsonl
├── docs/
├── src/
├── main.py
├── requirements.txt
├── .env.example
├── .gitignore
└── README.md

Setup Instructions

1. Clone the repository:

git clone https://github.com/bhuvanasreeee/AtmoSync.git

2. Open the project folder:

cd AtmoSync

3. Create a virtual environment:

python -m venv venv

4. Activate the virtual environment on Windows:

venv\Scripts\activate

5. Install dependencies:

pip install -r requirements.txt

Run the Simulator

Execute:

python main.py

The simulator continuously generates readings for three containers.

Press "CTRL + C" to stop the simulator.

Data Storage

Generated and validated sensor readings are stored locally in:

data/sensor_readings.jsonl

Each line contains one JSON sensor reading.

Data Validation

The simulator checks:

- Missing required fields.
- Invalid container IDs.
- Invalid timestamps.
- Non-numeric sensor values.
- Values outside the simulator's configured ranges.

Current Progress

- Python project environment configured.
- IoT sensor data simulator developed.
- Multiple container simulation implemented.
- Sensor data validation implemented.
- JSONL data storage implemented.
- Simulator testing completed.
- Apache Kafka 4.4.0 setup completed.
- Kafka broker started successfully.
- Kafka topic `container-sensor-events` created successfully.
- Python Kafka library (kafka-python) installed.
- Python Kafka producer developed.
- IoT simulator connected to Kafka topic `container-sensor-events`.
- Sensor data transmission to Kafka tested successfully.
- Python Kafka consumer developed.
- Kafka consumer connected to `container-sensor-events`.
- Incoming sensor messages received successfully.
- Sensor data validation performed by the consumer.
- Kafka producer-consumer communication tested successfully.
- Snowflake account activated and configured.
- Created Snowflake database `ATMOSYNC_DB`.
- Created `RAW` schema.
- Created `SENSOR_READINGS` table for raw sensor data.
- Created `COMMODITY_PRICES` table for raw commodity pricing data.
- Verified both table structures using DESCRIBE TABLE.
- Snowflake Python connector configured successfully.
- Kafka consumer connected to Snowflake.
- Sensor readings inserted into the Snowflake SENSOR_READINGS table.
- Sensor data ingestion verified by querying Snowflake.
- Snowflake connection established from Python.
- Kafka consumer integrated with Snowflake.
- Sensor readings successfully inserted into the SENSOR_READINGS table.
- Mock commodity pricing data prepared and inserted into the COMMODITY_PRICES table.
- Verified sensor readings and commodity pricing records using Snowflake SQL queries.
- Kafka consumer connected to Snowflake successfully.
- Sensor readings inserted into the Snowflake SENSOR_READINGS table.
- End-to-end sensor data ingestion tested successfully.
- Sensor records verified using SQL queries in Snowflake.
- Mock commodity pricing data stored and verified in Snowflake.
- Configured dbt sources for the AtmoSync raw Snowflake data.
- Defined the `ATMOSYNC_DB` database and `RAW` schema in the dbt source configuration.
- Registered `SENSOR_READINGS` as a dbt source.
- Registered `COMMODITY_PRICES` as a dbt source.
- Successfully validated the dbt project using `dbt parse`.
- Verified both source tables using `dbt ls --resource-type source`.
- Created a dbt staging model for sensor readings.
- Used the raw SENSOR_READINGS source table from Snowflake.
- Cleaned sensor data by selecting required columns and standardizing column names.
- Filtered records with missing container IDs and timestamps.
- Successfully executed the staging model and created the RAW.STG_SENSOR_READINGS view in Snowflake.
- Created `container_routes.csv` seed data with container IDs, origins, destinations, routes, and commodities.
- Successfully loaded the container route seed data into the Snowflake `RAW.CONTAINER_ROUTES` table using dbt.
- Created the intermediate model `int_sensor_readings_with_routes.sql` to join sensor readings with container route information.
- Successfully executed the intermediate model and created the `RAW.INT_SENSOR_READINGS_WITH_ROUTES` view in Snowflake.
- Added `not_null` data tests for the intermediate model and successfully passed all 5 tests.
- Created the dbt staging model `stg_commodity_prices`.
- Connected the model to the raw `COMMODITY_PRICES` table in Snowflake.
- Cleaned commodity IDs and market names using TRIM().
- Filtered records with missing required fields and non-positive prices.
- Successfully created the `RAW.STG_COMMODITY_PRICES` view in Snowflake.
- Added six `not_null` data tests and successfully passed all six tests.
- Verified all six commodity price records in Snowflake.
## Spoilage Risk and Arbitrage Analytics
## – Apache Superset Dashboard Setup

- Installed and configured Apache Superset using Docker Desktop.
- Connected Apache Superset to the AtmoSync Snowflake database.
- Verified access to the RAW tables and dbt views.
- Created the `int_spoilage_arbitrage` dataset.
- Created the first table chart: AtmoSync - Spoilage Arbitrage Opportunities.
- Created and saved the AtmoSync Micro-Climate Analytics Dashboard.
- Rebuilt and tested the updated commodity price staging and spoilage arbitrage models.

Note: Commodity prices and related calculations currently use illustrative demo data. Additional dashboard visualizations and integration work are planned for the remaining Week 4 tasks.

AtmoSync uses dbt models to combine the latest container sensor readings with route information and illustrative commodity spoilage assumptions.

The `int_container_spoilage_risk` model estimates remaining quality hours using temperature and humidity deviations.

The `int_spoilage_arbitrage` model combines spoilage risk, alternative-market distance, estimated travel time, transport cost, and commodity prices to evaluate potential rerouting opportunities.

**Note:** Spoilage parameters, route distances, travel times, transport costs, and mock prices are illustrative demo assumptions. They are not validated scientific predictions or live market data.

### Container Health Charts

- Created a container temperature monitoring chart using Apache Superset.
- Created a container humidity monitoring chart.
- Created a container vibration monitoring chart.
- Used the Snowflake dbt staging dataset `STG_SENSOR_READINGS`.
- Configured time-based visualizations using `READING_TIMESTAMP`.
- Added all three charts to the AtmoSync Micro-Climate Analytics Dashboard.
- Verified that all three charts display data successfully.

Note: Sensor readings are simulated data generated by the AtmoSync IoT simulator.

### At-Risk Container and Spoilage Trend Analysis

- Created an at-risk container monitoring table using the `INT_CONTAINER_SPOILAGE_RISK` dataset.
- Displayed container IDs, timestamps, temperature, humidity, destination, commodity and data-quality indicators.
- Created a spoilage trend analysis chart using the estimated remaining quality hours.
- Added both visualizations to the existing AtmoSync Micro-Climate Analytics Dashboard.
- Verified that the visualizations display the available sample records.

Note: Sensor readings are simulated, and spoilage estimates are model-based calculations rather than validated real-world predictions.

### Arbitrage Dashboard Development

- Created the Arbitrage Opportunities and Rerouting table in Apache Superset.
- Created the Estimated Net Arbitrage by Alternative Market bar chart.
- Used the `int_spoilage_arbitrage` dataset.
- Configured `ALTERNATIVE_MARKET` as the X-axis.
- Corrected the SQL metric using `ESTIMATED_NET_ARBITRAGE_MARGIN_INR`.
- Added both visualizations to the AtmoSync Micro-Climate Analytics Dashboard.
- Verified that both charts are visible.


### Automated dbt Execution and Notifications

- Created a batch script named `run_dbt.bat` to automate dbt execution.
- Configured automated execution of staging and intermediate dbt models in Snowflake.
- Created a PowerShell notification script named `notify_dbt.ps1`.
- Integrated success and failure notification handling with the dbt execution script.
- Recorded notification timestamps, execution status and log details in `logs/notification.log`.
- Configured a daily execution task using Windows Task Scheduler.
- Tested successful dbt execution and verified automatic success notification logging.
- Tested success and failure notification scenarios.

Note: Notifications are currently recorded locally in the project log. Email and Slack delivery are not configured.

### Future Development

- Configure external email or Slack alerts, where access is available.
- Perform final pipeline testing and query optimization.
- Complete project documentation and architecture details.
- Prepare final dashboard screenshots and project demonstration.

### Pipeline Testing and Data Quality Improvements

- Reviewed the dbt staging and intermediate SQL models.
- Improved spoilage-risk data quality validation by checking both reference temperature and reference humidity.
- Rebuilt the corrected `int_container_spoilage_risk` model successfully in Snowflake.
- Executed all 12 dbt data tests successfully with no failures.
- Performed a full dbt build, including models, seeds and data tests.
- Verified that all 22 build operations completed successfully.
- Updated `.gitignore` to exclude the separate Apache Superset source repository.

Future Development

- Snowflake data storage.
- dbt-based data transformation.
- SQL analytics.
- Apache Superset dashboards.

---

Project: AtmoSync – Micro-Climate Arbitrage Analytics