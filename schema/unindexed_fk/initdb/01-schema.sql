CREATE TABLE customers (
  id int PRIMARY KEY
);
CREATE TABLE orders (
  id          serial PRIMARY KEY,
  customer_id int    NOT NULL REFERENCES customers (id)
);

INSERT INTO customers SELECT g FROM generate_series(1, 20000) g;
INSERT INTO orders (customer_id)
SELECT (random() * 9999)::int + 1 FROM generate_series(1, 2000000);

ANALYZE customers;
ANALYZE orders;
