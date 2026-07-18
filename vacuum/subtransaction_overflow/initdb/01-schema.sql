CREATE TABLE hot (
  id int PRIMARY KEY,
  v  int NOT NULL
);
INSERT INTO hot SELECT g, 0 FROM generate_series(1, 5000) g;
