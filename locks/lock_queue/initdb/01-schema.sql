CREATE TABLE items (
  id  int PRIMARY KEY,
  val int NOT NULL
);
INSERT INTO items SELECT g, 0 FROM generate_series(1, 100000) g;
