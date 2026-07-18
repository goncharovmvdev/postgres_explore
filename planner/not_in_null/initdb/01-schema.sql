CREATE TABLE customers (
  id int PRIMARY KEY
);
CREATE TABLE blacklist (
  customer_id int   -- nullable, of course
);

INSERT INTO customers SELECT g FROM generate_series(1, 1000000) g;
INSERT INTO blacklist SELECT g * 10 FROM generate_series(1, 100000) g;
INSERT INTO blacklist VALUES (NULL);

ANALYZE customers;
ANALYZE blacklist;
