CREATE TABLE payments (
  id      serial PRIMARY KEY,
  account int    NOT NULL,
  pad     text   NOT NULL
);

INSERT INTO payments (account, pad)
SELECT g, repeat('x', 100) FROM generate_series(1, 3000000) g;

ANALYZE payments;
