CREATE TABLE items (
  id  int    NOT NULL,
  val bigint NOT NULL
);

INSERT INTO items SELECT g, 0 FROM generate_series(1, 1000000) g;

ALTER TABLE items REPLICA IDENTITY FULL;
CREATE PUBLICATION pub FOR TABLE items;
