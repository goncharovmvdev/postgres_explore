CREATE TABLE readings (
  id  serial PRIMARY KEY,
  val float8 NOT NULL
);

INSERT INTO readings (val)
SELECT random() FROM generate_series(1, 5000000);

VACUUM ANALYZE readings;
