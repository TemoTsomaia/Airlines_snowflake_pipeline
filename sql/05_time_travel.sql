-- DDL Queries

-- 1. UNDROP
-- First we simulate something bad like accidentally dropping table
DROP TABLE airline_db.gold_layer.summary_flights_data;

-- After, we check if it's really gone
SELECT * FROM airline_db.gold_layer.summary_flights_data; -- ERROR

-- Time trave to fix that
UNDROP TABLE airline_db.gold_layer.summary_flights_data;


-- 2. CREATE CLONE AT
-- This creates a brand new table, filled with the exact data from 5 minutes ago
CREATE OR REPLACE TABLE airline_db.gold_layer.summary_flights_backup
CLONE airline_db.gold_layer.summary_flights_data
AT (OFFSET => -60*5);





-- DML Queries

-- 1. SELECT AT
-- Imagine accidental deletion of all flights with "Delayed" status
DELETE FROM airline_db.gold_layer.summary_flights_data WHERE flight_status = 'Delayed';

-- Look at the data exactly as it existed 2 minutes ago to find our missing rows.
SELECT * FROM airline_db.gold_layer.summary_flights_data AT (OFFSET => -60*2)
WHERE flight_status = 'Delayed';



-- 2. INSERT SELECT AT
-- Fixing problem, created via previous query
INSERT INTO airline_db.gold_layer.summary_flights_data
SELECT * FROM airline_db.gold_layer.summary_flights_data AT (OFFSET => -60*2)
WHERE flight_status = 'Delayed';