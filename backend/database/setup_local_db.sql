-- PharmaCompare: one-time local MySQL setup for a new machine.
-- Creates the database and the app user that backend/.env expects.
-- Run as MySQL root:
--   & "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe" -u root -p -e "source C:/PharmaCompare/backend/database/setup_local_db.sql"
-- Safe to re-run. If you change DB_PASSWORD in backend/.env, change it here too.

CREATE DATABASE IF NOT EXISTS pharmacompare
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

CREATE USER IF NOT EXISTS 'pharmacompare_app'@'localhost' IDENTIFIED BY 'pharmacompare_secret';
ALTER USER 'pharmacompare_app'@'localhost' IDENTIFIED BY 'pharmacompare_secret';

GRANT ALL PRIVILEGES ON pharmacompare.* TO 'pharmacompare_app'@'localhost';
FLUSH PRIVILEGES;

SELECT 'pharmacompare database and pharmacompare_app user are ready' AS status;
