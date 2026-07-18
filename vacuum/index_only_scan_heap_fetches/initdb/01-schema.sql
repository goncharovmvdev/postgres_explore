CREATE TABLE readings (
  sensor int NOT NULL,
  val    int NOT NULL
);

INSERT INTO readings
SELECT g / 4, (g * 7) % 1000 FROM generate_series(1, 4000000) g;

CREATE INDEX readings_sensor_idx ON readings (sensor);
ANALYZE readings;   -- statistics yes; the visibility map — no, that's VACUUM's job
