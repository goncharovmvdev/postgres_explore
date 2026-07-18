CREATE TABLE users (
  id   serial PRIMARY KEY,
  name text NOT NULL
);

CREATE TABLE orders (
  id      serial PRIMARY KEY,
  user_id int NOT NULL REFERENCES users
);

CREATE TABLE order_items (
  id       serial PRIMARY KEY,
  order_id int NOT NULL REFERENCES orders,
  qty      int NOT NULL
);

INSERT INTO users (name)
SELECT 'user ' || g FROM generate_series(1, 100000) g;

INSERT INTO orders (user_id)
SELECT (random() * 99999)::int + 1 FROM generate_series(1, 300000);

INSERT INTO order_items (order_id, qty)
SELECT (random() * 299999)::int + 1, (random() * 5)::int + 1
FROM generate_series(1, 900000);

CREATE INDEX ON orders (user_id);
CREATE INDEX ON order_items (order_id);
ANALYZE users, orders, order_items;
