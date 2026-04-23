USE ROLE ACCOUNTADMIN;

CREATE ROLE IF NOT EXISTS JUNIOR_ANALYST;
CREATE ROLE IF NOT EXISTS SENIOR_ANALYST;
CREATE ROLE IF NOT EXISTS EXECUTIVE_BOARD;

GRANT USAGE ON DATABASE airline_db TO ROLE JUNIOR_ANALYST;
GRANT USAGE ON SCHEMA airline_db.gold_layer TO ROLE JUNIOR_ANALYST;

GRANT USAGE ON DATABASE airline_db TO ROLE SENIOR_ANALYST;
GRANT USAGE ON SCHEMA airline_db.gold_layer TO ROLE SENIOR_ANALYST;

GRANT USAGE ON DATABASE airline_db TO ROLE EXECUTIVE_BOARD;
GRANT USAGE ON SCHEMA airline_db.gold_layer TO ROLE EXECUTIVE_BOARD;



GRANT ROLE JUNIOR_ANALYST TO USER TSOMAIATEMO;
GRANT ROLE SENIOR_ANALYST TO USER TSOMAIATEMO;
GRANT ROLE EXECUTIVE_BOARD TO USER TSOMAIATEMO;



CREATE OR REPLACE SECURE VIEW airline_db.gold_layer.vw_secure_summary_flights AS
SELECT * FROM airline_db.gold_layer.summary_flights_data;



GRANT SELECT ON VIEW airline_db.gold_layer.vw_secure_summary_flights TO ROLE JUNIOR_ANALYST;
GRANT SELECT ON VIEW airline_db.gold_layer.vw_secure_summary_flights TO ROLE SENIOR_ANALYST;
GRANT SELECT ON VIEW airline_db.gold_layer.vw_secure_summary_flights TO ROLE EXECUTIVE_BOARD;



CREATE OR REPLACE ROW ACCESS POLICY airline_db.gold_layer.tiered_rls_policy
AS (status_val VARCHAR) RETURNS BOOLEAN ->

    -- Executives and Admins see absolutely everything
    CURRENT_ROLE() IN ('EXECUTIVE_BOARD', 'ACCOUNTADMIN', 'SYSADMIN')

    -- Senior Analysts ONLY see 'On Time' flights
    OR (CURRENT_ROLE() = 'SENIOR_ANALYST' AND status_val = 'On Time')

    -- Junior Analysts ONLY see 'Cancelled' flights
    OR (CURRENT_ROLE() = 'JUNIOR_ANALYST' AND status_val = 'Cancelled')

    -- Default deny for anyone else
    OR FALSE;



ALTER VIEW airline_db.gold_layer.vw_secure_summary_flights
ADD ROW ACCESS POLICY airline_db.gold_layer.tiered_rls_policy ON (flight_status);



-- Junior Analyst returns 'Cancelled')
USE ROLE JUNIOR_ANALYST;
SELECT DISTINCT flight_status FROM airline_db.gold_layer.vw_secure_summary_flights;

-- Senior Analyst returns only 'On Time'
USE ROLE SENIOR_ANALYST;
SELECT DISTINCT flight_status FROM airline_db.gold_layer.vw_secure_summary_flights;

-- Executive board return ('Delayed', 'On_time', 'Cancelled')
USE ROLE EXECUTIVE_BOARD;
SELECT DISTINCT flight_status FROM airline_db.gold_layer.vw_secure_summary_flights;