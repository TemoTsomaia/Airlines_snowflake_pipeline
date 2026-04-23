TRUNCATE TABLE airline_db.bronze_layer.raw_flights_data;
TRUNCATE TABLE airline_db.silver_layer.staging_flights_data;
TRUNCATE TABLE airline_db.gold_layer.summary_flights_data;

SELECT * FROM airline_db.bronze_layer.pipeline_audit_log
ORDER BY execution_time DESC;

select count(*) from airline_db.bronze_layer.raw_flights_data
select count(*) from airline_db.silver_layer.staging_flights_data
select count(*) from airline_db.gold_layer.summary_flights_data