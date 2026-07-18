CREATE TABLE big (
  id  int  NOT NULL,
  k   int  NOT NULL,
  pad text NOT NULL
);

INSERT INTO big
SELECT g, (random() * 1e9)::int, repeat('x', 100)
FROM generate_series(1, 1000000) g;

ANALYZE big;
