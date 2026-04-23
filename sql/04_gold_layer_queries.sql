-- USE DATABASE airline_db;
-- USE SCHEMA gold_layer;



CREATE OR REPLACE TABLE airline_db.gold_layer.summary_flights_data (
    departure_date DATE,
    country_name VARCHAR,
    ticket_type VARCHAR,
    flight_status VARCHAR,
    total_passengers INT,
    unique_destinations INT,
    avg_passenger_age INT
);



CREATE OR REPLACE STREAM airline_db.silver_layer.stg_flights_stream
ON TABLE airline_db.silver_layer.staging_flights_data;



CREATE OR REPLACE PROCEDURE airline_db.gold_layer.load_gold_summary()
RETURNS STRING
LANGUAGE SQL
AS
$$
BEGIN
    IF (SYSTEM$STREAM_HAS_DATA('AIRLINE_DB.SILVER_LAYER.STG_FLIGHTS_STREAM')) THEN

        INSERT INTO airline_db.gold_layer.summary_flights_data (
            departure_date, country_name, ticket_type, flight_status,
            total_passengers, unique_destinations, avg_passenger_age
        )
        SELECT
            departure_date, country_name, ticket_type, flight_status,
            COUNT(passenger_id), COUNT(DISTINCT arrival_airport), ROUND(AVG(age), 0)
        FROM airline_db.silver_layer.stg_flights_stream
        WHERE METADATA$ACTION = 'INSERT'
        GROUP BY departure_date, country_name, ticket_type, flight_status;

        LET row_count INT := SQLROWCOUNT;

        INSERT INTO airline_db.bronze_layer.pipeline_audit_log (procedure_name, table_affected, rows_inserted, status)
        VALUES ('load_gold_summary', 'summary_flights_data', :row_count, 'SUCCESS');

        RETURN 'Gold data successfully aggregated and logged!';
    ELSE
        RETURN 'No new data in Silver stream. Skipped load.';
    END IF;

EXCEPTION
    WHEN OTHER THEN
        LET error_msg STRING := SQLERRM;
        INSERT INTO airline_db.bronze_layer.pipeline_audit_log (procedure_name, table_affected, rows_inserted, status)
        VALUES ('load_gold_summary', 'summary_flights_data', 0, 'FAILED: ' || :error_msg);
        RETURN 'Procedure failed. Error logged to audit table.';
END;
$$;