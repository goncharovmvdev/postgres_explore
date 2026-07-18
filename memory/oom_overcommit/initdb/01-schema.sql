CREATE TABLE big (
  id  serial PRIMARY KEY,
  val float8 NOT NULL,
  pad text   NOT NULL
);

INSERT INTO big (val, pad)
SELECT random(), repeat('x', 60) FROM generate_series(1, 4000000);

VACUUM ANALYZE big;
