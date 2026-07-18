CREATE TABLE IF NOT EXISTS waste (id int, pad text);
INSERT INTO waste SELECT g, repeat('x', 200) FROM generate_series(1, 2000000) g;
DELETE FROM waste;
CHECKPOINT;
CHECKPOINT;
