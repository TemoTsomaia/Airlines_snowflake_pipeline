# Airline Data Pipeline: Snowflake & Apache Airflow Architecture

## 📌 Project Overview
This project is an end-to-end Enterprise Data Warehouse (DWH) pipeline built on **Snowflake** and orchestrated via **Apache Airflow**. It ingests raw airline data and processes it through a Medallion Architecture (Bronze, Silver, Gold), implementing enterprise-grade features like automated audit logging, Time Travel disaster recovery, and dynamic Row-Level Security (RLS).

## 🏗 Architecture & Data Flow
The data pipeline follows a strict 3-tier staging architecture. Data movement is driven by Snowflake **Streams** tracking changes and **Stored Procedures** handling the logic.

1. **Bronze Layer (Raw Data):** * Ingests 1-to-1 raw CSV files from an external stage using `COPY INTO`.
   * **Table:** `raw_flights_data`
2. **Silver Layer (Staging):** * Reads from a Bronze Stream. Cleans data types (e.g., casting ages to INT, dates to DATE).
   * **Table:** `staging_flights_data`
3. **Gold Layer (Aggregated):** * Reads from a Silver Stream. Aggregates data to provide analytical metrics like `total_passengers`, `unique_destinations`, and `avg_passenger_age` grouped by date and country.
   * **Table:** `summary_flights_data`

## ⚙️ Core Features Implemented

### 1. Airflow Orchestration (`dags/`)
The entire ETL process is automated using an Apache Airflow DAG running on a local Docker container environment. The DAG executes the Snowflake stored procedures in sequential order.

### 2. Custom Audit Logging (`sql/02_bronze_layer_queries.sql`)
A custom `pipeline_audit_log` table tracks every execution. The stored procedures are wrapped in `EXCEPTION` blocks (try/catch). 
* On success: Logs the exact `SQLROWCOUNT` moved during the run.
* On failure: Catches the error, logs a 0 row count, and records the specific error message.

### 3. Disaster Recovery via Time Travel (`sql/05_time_travel.sql`)
Demonstrated Snowflake's continuous data protection capabilities:
* **DDL Recovery:** Using `UNDROP` to instantly recover a dropped table, and `CREATE CLONE ... AT` to duplicate table structures.
* **DML Recovery:** Using `INSERT ... SELECT ... AT` to surgically recover specific rows from the past without reverting the entire table.

### 4. Enterprise Data Security (`sql/06_roles_settings.sql`)
Implemented a Secure View protected by a Tiered **Row-Level Security (RLS)** policy to restrict data access based on user authorization:
* `JUNIOR_ANALYST`: Restricted to viewing only 'Cancelled' flight exceptions.
* `SENIOR_ANALYST`: Restricted to analyzing 'On Time' flight metrics.
* `EXECUTIVE_BOARD`: Unrestricted access to all data statuses.

## 🚀 How to Run
2. Run `docker-compose up -d` to spin up the Airflow environment.
3. Execute `sql/01_architecture_setup.sql` in Snowflake to build the initial schemas.
4. Add a Snowflake connection in the Airflow UI named `snowflake_airlines`.
5. Trigger the `airline_data_pipeline` DAG.
6. You can play with data and roles!