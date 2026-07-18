CREATE TABLE report_data (id int PRIMARY KEY, val int);
INSERT INTO report_data SELECT g, g FROM generate_series(1, 1000000) g;
