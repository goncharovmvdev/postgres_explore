CREATE TABLE addresses AS
SELECT 'city_' || ((g % 1000) / 10) AS city,
       'zip_'  ||  (g % 1000)       AS zip,
       g                            AS id
FROM generate_series(1, 1000000) g;

ANALYZE addresses;
