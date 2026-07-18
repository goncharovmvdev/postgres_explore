CREATE TABLE readings (
  id     serial PRIMARY KEY,
  sensor int    NOT NULL,
  val    float8 NOT NULL,
  pad    text   NOT NULL
);

INSERT INTO readings (sensor, val, pad)
SELECT (random() * 9999)::int + 1, random(), repeat('x', 100)
FROM generate_series(1, 2000000);

CREATE INDEX readings_sensor_idx ON readings (sensor);
ANALYZE readings;
