CREATE TABLE orders (
  id     int  PRIMARY KEY,
  status text NOT NULL
);
CREATE TABLE items (
  order_id int     NOT NULL,
  amount   numeric NOT NULL
);
CREATE INDEX orders_status_idx  ON orders (status);
CREATE INDEX items_order_id_idx ON items (order_id);

INSERT INTO orders SELECT g, 'done' FROM generate_series(1, 1000000) g;
INSERT INTO items  SELECT (random() * 999999)::int + 1, random() * 100
                   FROM generate_series(1, 2000000);

ANALYZE orders;
ANALYZE items;
