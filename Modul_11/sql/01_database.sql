SELECT VERSION();
SELECT @@version_comment;
SHOW DATABASES;
SHOW ENGINES;
SHOW VARIABLES LIKE 'character_set_server';
SHOW VARIABLES LIKE 'collation_server';
SHOW VARIABLES LIKE 'autocommit';
SHOW VARIABLES LIKE 'transaction_isolation';

SELECT
    JSON_VALID('{"layanan":"Cuci Setrika"}') AS json_valid,
    JSON_EXTRACT('{"layanan":"Cuci Setrika"}', '$.layanan') AS layanan;

SELECT NOW();

CREATE DATABASE db_laundry DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE db_laundry;

SELECT DATABASE(), @@character_set_database, @@collation_database;
