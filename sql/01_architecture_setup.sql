CREATE DATABASE IF NOT EXISTS airline_db;

CREATE SCHEMA IF NOT EXISTS airline_db.bronze_layer;
CREATE SCHEMA IF NOT EXISTS airline_db.silver_layer;
CREATE SCHEMA IF NOT EXISTS airline_db.gold_layer;

CREATE STAGE IF NOT EXISTS airline_db.bronze_layer.raw_data_stage;

USE DATABASE airline_db;