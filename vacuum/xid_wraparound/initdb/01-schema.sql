CREATE TABLE big (
  id  int  PRIMARY KEY,
  pad text NOT NULL
);
INSERT INTO big SELECT g, repeat('x', 100) FROM generate_series(1, 1000000) g;
