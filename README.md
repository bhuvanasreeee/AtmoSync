# AtmoSync – Micro-Climate Arbitrage Analytics

## 1. Project Overview

AtmoSync is a data analytics project designed to monitor environmental conditions during the transportation of perishable goods.

It analyzes temperature, humidity and vibration readings from simulated cold-chain containers to identify potential spoilage risks and evaluate alternative-market rerouting opportunities.

The project integrates Python, Apache Kafka, Snowflake, dbt, SQL and Apache Superset to transform sensor and commodity data into analytical insights and interactive visualizations.

## 2. Technology Stack

| Technology | Purpose |
|---|---|
| Python | IoT sensor data simulation and integration |
| Apache Kafka 4.4.0 | Sensor event streaming |
| Snowflake | Cloud data warehouse |
| dbt Core | Data transformation and testing |
| SQL | Data modelling and analytics |
| Apache Superset | Interactive dashboards |
| Docker Desktop | Superset environment |
| PowerShell and Batch | Pipeline automation and notification logging |
| Windows Task Scheduler | Scheduled dbt execution |
| Git and GitHub | Version control |

## 3. Sensor Parameters

The Python IoT simulator generates readings for multiple containers.

- Container ID
- Timestamp
- Temperature (°C)
- Humidity (%)
- Vibration level

The generated readings are validated and stored locally in JSONL format.

## 4. Project Structure

```text
AtmoSync/
│
├── atmosync/
│   ├── models/
│   ├── seeds/
│   ├── dbt_project.yml
│   └── ...
│
├── data/
│   └── sensor_readings.jsonl
│
├── docs/
│   ├── architecture.md
│   └── screenshots/
│       ├── 01_container_health_monitoring.png
│       ├── 02_spoilage_and_arbitrage_analysis.png
│       └── 03_estimated_net_arbitrage_by_market.png
│
├── logs/
│   ├── dbt_automation.log
│   └── notification.log
│
├── src/
├── dbt_venv/
├── venv/
│
├── main.py
├── consumer.py
├── snowflake_writer.py
├── snowflake_test.py
├── snowflake_insert_test.py
├── run_dbt.bat
├── notify_dbt.ps1
├── requirements.txt
├── .env.example
├── .gitignore
└── README.md
```

Note: The separate Apache Superset source repository is excluded from Git tracking.

## 5. Setup Instructions

### Clone the Repository

```bash
git clone https://github.com/bhuvanasreeee/AtmoSync.git
```

### Open the Project Folder

```bash
cd AtmoSync
```

### Create a Python Virtual Environment

```bash
python -m venv venv
```

### Activate the Environment on Windows

```powershell
venv\Scripts\activate
```

### Install Dependencies

```bash
pip install -r requirements.txt
```

### Configure Environment Variables

Use `.env.example` as a reference and configure the required environment variables in your local `.env` file.

Do not commit passwords, credentials or other secrets to GitHub.

## 6. Python IoT Simulator

The simulator generates sensor readings for three containers.

Run the simulator using:

```bash
python main.py
```

The simulator continuously generates readings.

Press `Ctrl + C` to stop execution.

### Data Storage

Generated and validated readings are stored in:

`data/sensor_readings.jsonl`

Each line contains one JSON sensor reading.

### Data Validation

The simulator checks:

- Missing required fields.
- Invalid container IDs.
- Invalid timestamps.
- Non-numeric sensor values.
- Values outside configured ranges.

## 7. Apache Kafka Integration

Apache Kafka 4.4.0 was configured for streaming container sensor events.

Implementation includes:

- Kafka broker setup and connectivity verification.
- Creation of the `container-sensor-events` topic.
- Installation of the `kafka-python` library.
- Development of a Python Kafka producer.
- Integration of the IoT simulator with the Kafka topic.
- Development of a Python Kafka consumer.
- Receiving and validating incoming sensor messages.
- Testing producer-consumer communication.

## 8. Snowflake Data Warehouse

Snowflake was configured as the project's cloud data warehouse.

Database:

`ATMOSYNC_DB`

Schema:

`RAW`

Raw tables:

- `SENSOR_READINGS`
- `COMMODITY_PRICES`

Implementation includes:

- Snowflake account and database configuration.
- Creation and verification of raw data tables.
- Configuration of the Snowflake Python connector.
- Integration of the Kafka consumer with Snowflake.
- Insertion and verification of sensor readings.
- Preparation and insertion of mock commodity pricing records.
- Verification of ingested data using Snowflake SQL queries.

## 9. dbt Data Transformation

dbt Core was configured with the Snowflake adapter to transform raw project data.

### Sources

- `SENSOR_READINGS`
- `COMMODITY_PRICES`

Both sources are registered in the dbt source configuration.

### Staging Models

- `stg_sensor_readings`
- `stg_commodity_prices`

These models clean raw sensor and commodity pricing data, standardize fields and filter invalid records.

### Intermediate Models

- `int_sensor_readings_with_routes`
- `int_container_spoilage_risk`
- `int_spoilage_arbitrage`

These models combine sensor readings, route information, commodity assumptions and market pricing data to generate analytical results.

### Seed Data

- `commodity_spoilage_assumptions`
- `container_routes`
- `market_distances`

These seed files provide supporting assumptions and route information.

### Data Quality Testing

The dbt project includes data tests to validate important fields and data quality.

The spoilage-risk model checks both reference temperature and reference humidity when determining commodity mapping status.

## 10. Spoilage Risk and Arbitrage Analytics

The `int_container_spoilage_risk` model estimates remaining quality hours using temperature and humidity deviations.

The `int_spoilage_arbitrage` model combines:

- Estimated remaining quality hours.
- Alternative-market distance.
- Estimated travel time.
- Transport cost.
- Commodity prices.

It calculates estimated net arbitrage margins and produces recommendation statuses for potential rerouting opportunities.

**Important:** Sensor readings are simulated. Spoilage parameters, route distances, travel times, transport costs and commodity prices are illustrative demo assumptions. They are not validated scientific predictions or live market data.

## 11. Apache Superset Dashboard

Apache Superset was installed and configured using Docker Desktop and connected to the AtmoSync Snowflake database.

The project dashboard is titled:

**AtmoSync – Micro-Climate Analytics Dashboard**

It contains seven visualizations:

1. Container Temperature Monitoring
2. Container Humidity Monitoring
3. Container Vibration Monitoring
4. At-Risk Container Monitoring
5. Spoilage Trend Analysis
6. Arbitrage Opportunities and Rerouting
7. Estimated Net Arbitrage by Alternative Market

### Dashboard Development

- Created container temperature, humidity and vibration charts.
- Created an at-risk container monitoring table.
- Created a spoilage trend analysis chart.
- Created an Arbitrage Opportunities and Rerouting table.
- Created an Estimated Net Arbitrage by Alternative Market bar chart.
- Used the `int_spoilage_arbitrage` dataset for arbitrage analysis.
- Configured `ALTERNATIVE_MARKET` as the X-axis.
- Used `ESTIMATED_NET_ARBITRAGE_MARGIN_INR` as the aggregation metric.
- Added all visualizations to the main dashboard.
- Verified that all seven visualizations are visible.

## 12. Automated dbt Execution and Notifications

A batch script named `run_dbt.bat` was created to automate dbt execution.

A PowerShell script named `notify_dbt.ps1` handles execution-status notifications.

Implementation includes:

- Automated execution of staging and intermediate dbt models.
- Success and failure status handling.
- Recording timestamps and execution details.
- Logging notification records in `logs/notification.log`.
- Configuring a daily execution task using Windows Task Scheduler.
- Testing successful dbt execution and notification logging.
- Testing success and failure notification scenarios.

**Note:** Notifications are currently recorded locally. External email and Slack delivery are not configured.

## 13. Pipeline Testing and Data Quality Improvements

- Reviewed staging and intermediate SQL models.
- Improved spoilage-risk data quality validation by checking reference temperature and reference humidity.
- Successfully rebuilt the corrected `int_container_spoilage_risk` model in Snowflake.
- Executed all 12 dbt data tests successfully.
- Performed a full dbt build, including seeds, models and data tests.
- Verified that all 22 build operations completed successfully.
- Updated `.gitignore` to exclude the separate Apache Superset source repository.

### Final dbt Build Results

| Build Result | Count |
|---|---:|
| Passed | 22 |
| Warnings in dbt summary | 0 |
| Errors | 0 |
| Skipped | 0 |
| Total operations | 22 |

The build included:

- 3 seeds
- 1 table model
- 6 view models
- 12 data tests

## 14. Architecture Documentation and Screenshots

The system architecture and data flow are documented in:

`docs/architecture.md`

Dashboard screenshots are stored in:

`docs/screenshots/`

The three screenshots are:

1. `01_container_health_monitoring.png`
2. `02_spoilage_and_arbitrage_analysis.png`
3. `03_estimated_net_arbitrage_by_market.png`


## 15. Conclusion

AtmoSync integrates IoT sensor simulation, event streaming, cloud data warehousing, data transformation and visualization into a cold-chain analytics workflow.

The project demonstrates how sensor readings and commodity information can be processed to monitor container conditions, estimate spoilage risks and evaluate potential alternative-market opportunities.

---

**Project:** AtmoSync – Micro-Climate Arbitrage Analytics