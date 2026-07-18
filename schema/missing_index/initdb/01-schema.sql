CREATE TABLE orders (
  id          serial  PRIMARY KEY,
  customer_id int     NOT NULL,
  total       numeric NOT NULL
);

INSERT INTO orders (customer_id, total)
SELECT (random() * 100000)::int, random() * 1000
FROM generate_series(1, 3000000);

ANALYZE orders;
