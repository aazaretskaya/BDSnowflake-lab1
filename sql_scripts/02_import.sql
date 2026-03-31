-- ====================================================
-- 02_import.sql – импорт данных из CSV-файлов
-- ====================================================

COPY mock_data FROM '/csv_data/MOCK_DATA.csv' DELIMITER ',' CSV HEADER;
COPY mock_data FROM '/csv_data/MOCK_DATA_1.csv' DELIMITER ',' CSV HEADER;
COPY mock_data FROM '/csv_data/MOCK_DATA_2.csv' DELIMITER ',' CSV HEADER;
COPY mock_data FROM '/csv_data/MOCK_DATA_3.csv' DELIMITER ',' CSV HEADER;
COPY mock_data FROM '/csv_data/MOCK_DATA_4.csv' DELIMITER ',' CSV HEADER;
COPY mock_data FROM '/csv_data/MOCK_DATA_5.csv' DELIMITER ',' CSV HEADER;
COPY mock_data FROM '/csv_data/MOCK_DATA_6.csv' DELIMITER ',' CSV HEADER;
COPY mock_data FROM '/csv_data/MOCK_DATA_7.csv' DELIMITER ',' CSV HEADER;
COPY mock_data FROM '/csv_data/MOCK_DATA_8.csv' DELIMITER ',' CSV HEADER;
COPY mock_data FROM '/csv_data/MOCK_DATA_9.csv' DELIMITER ',' CSV HEADER;