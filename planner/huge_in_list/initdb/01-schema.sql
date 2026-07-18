CREATE TABLE items (
  id  int PRIMARY KEY,
  val int NOT NULL
);

INSERT INTO items SELECT g, g FROM generate_series(1, 1000000) g;
ANALYZE items;
