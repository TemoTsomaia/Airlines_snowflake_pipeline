-- USE DATABASE airline_db;
-- USE SCHEMA silver_layer;



CREATE OR REPLACE TABLE staging_flights_data (
    passenger_id VARCHAR,
    first_name VARCHAR,
    last_name VARCHAR,
    gender VARCHAR,
    age INT,
    nationality VARCHAR,
    airport_name VARCHAR,
    airport_country_code VARCHAR,
    country_name VARCHAR,
    airport_continent VARCHAR,
    continents VARCHAR,
    departure_date DATE,
    arrival_airport VARCHAR,
    pilot_name VARCHAR,
    flight_status VARCHAR,
    ticket_type VARCHAR,
    passenger_status VARCHAR
);



CREATE OR REPLACE STREAM airline_db.bronze_layer.raw_flights_stream
ON TABLE airline_db.bronze_layer.raw_flights_data;



CREATE OR REPLACE PROCEDURE airline_db.silver_layer.load_stg_flights()
RETURNS STRING
LANGUAGE SQL
AS
$$
BEGIN
    IF (SYSTEM$STREAM_HAS_DATA('AIRLINE_DB.BRONZE_LAYER.RAW_FLIGHTS_STREAM')) THEN

        INSERT INTO airline_db.silver_layer.staging_flights_data (
            passenger_id, first_name, last_name, gender, age, nationality,
            airport_name, airport_country_code, country_name, airport_continent,
            continents, departure_date, arrival_airport, pilot_name,
            flight_status, ticket_type, passenger_status
        )
        SELECT
            passenger_id, first_name, last_name, gender, TRY_CAST(age AS INT),
            nationality, airport_name, airport_country_code, country_name, airport_continent,
            continents, TRY_TO_DATE(departure_date, 'MM/DD/YYYY'), arrival_airport, pilot_name,
            flight_status, ticket_type, passenger_status
        FROM airline_db.bronze_layer.raw_flights_stream
        WHERE METADATA$ACTION = 'INSERT';

        LET row_count INT := SQLROWCOUNT;

        INSERT INTO airline_db.bronze_layer.pipeline_audit_log (procedure_name, table_affected, rows_inserted, status)
        VALUES ('load_stg_flights', 'staging_flights_data', :row_count, 'SUCCESS');

        RETURN 'Silver data successfully loaded and logged!';
    ELSE
        RETURN 'No new data in stream. Skipped load.';
    END IF;

EXCEPTION
    WHEN OTHER THEN
        LET error_msg STRING := SQLERRM;
        INSERT INTO airline_db.bronze_layer.pipeline_audit_log (procedure_name, table_affected, rows_inserted, status)
        VALUES ('load_stg_flights', 'staging_flights_data', 0, 'FAILED: ' || :error_msg);
        RETURN 'Procedure failed. Error logged to audit table.';
END;
$$;