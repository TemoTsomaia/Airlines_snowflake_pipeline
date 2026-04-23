-- USE DATABASE airline_db;
-- USE SCHEMA bronze_layer;



CREATE TABLE IF NOT EXISTS airline_db.bronze_layer.pipeline_audit_log (
    log_id INT AUTOINCREMENT START 1 INCREMENT 1,
    execution_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP(),
    procedure_name VARCHAR,
    table_affected VARCHAR,
    rows_inserted INT,
    status VARCHAR
);



CREATE TABLE IF NOT EXISTS raw_flights_data (
    csv_row_index VARCHAR,
    passenger_id VARCHAR,
    first_name VARCHAR,
    last_name VARCHAR,
    gender VARCHAR,
    age VARCHAR,
    nationality VARCHAR,
    airport_name VARCHAR,
    airport_country_code VARCHAR,
    country_name VARCHAR,
    airport_continent VARCHAR,
    continents VARCHAR,
    departure_date VARCHAR,
    arrival_airport VARCHAR,
    pilot_name VARCHAR,
    flight_status VARCHAR,
    ticket_type VARCHAR,
    passenger_status VARCHAR
);



CREATE OR REPLACE PROCEDURE airline_db.bronze_layer.load_raw_flights()
RETURNS STRING
LANGUAGE SQL
AS
$$
BEGIN
    COPY INTO airline_db.bronze_layer.raw_flights_data
    FROM @airline_db.bronze_layer.airline_data_stage
    FILE_FORMAT = (TYPE = 'CSV' SKIP_HEADER = 1 FIELD_OPTIONALLY_ENCLOSED_BY = '"')
    FORCE = TRUE;

    LET row_count INT := SQLROWCOUNT;

    INSERT INTO airline_db.bronze_layer.pipeline_audit_log (procedure_name, table_affected, rows_inserted, status)
    VALUES ('load_raw_flights', 'raw_flights_data', :row_count, 'SUCCESS');

    RETURN 'Raw data successfully loaded and logged!';

EXCEPTION
    WHEN OTHER THEN
        LET error_msg STRING := SQLERRM;
        INSERT INTO airline_db.bronze_layer.pipeline_audit_log (procedure_name, table_affected, rows_inserted, status)
        VALUES ('load_raw_flights', 'raw_flights_data', 0, 'FAILED: ' || :error_msg);

        RETURN 'Procedure failed. Error logged to audit table.';
END;
$$;