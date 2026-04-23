from datetime import datetime
from airflow.sdk import dag
from airflow.providers.common.sql.operators.sql import SQLExecuteQueryOperator

@dag(
    dag_id='airline_data_pipeline',
    start_date=datetime(2026, 1, 1),
    schedule=None,
    catchup=False,
    tags=['airline', 'etl']
)
def airline_ingestion_pipeline():

    load_bronze = SQLExecuteQueryOperator(
        task_id='load_bronze_layer',
        conn_id='snowflake_airlines',
        sql="CALL airline_db.bronze_layer.load_raw_flights();",
        autocommit=True
    )

    load_silver = SQLExecuteQueryOperator(
        task_id='load_silver_layer',
        conn_id='snowflake_airlines',
        sql="CALL airline_db.silver_layer.load_stg_flights();",
        autocommit=True
    )

    load_gold = SQLExecuteQueryOperator(
        task_id='load_gold_layer',
        conn_id='snowflake_airlines',
        sql="CALL airline_db.gold_layer.load_gold_summary();",
        autocommit=True
    )

    load_bronze >> load_silver >> load_gold

airline_ingestion_pipeline()