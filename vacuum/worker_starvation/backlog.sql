DELETE FROM fat1 WHERE id % 4 = 0;
DELETE FROM fat2 WHERE id % 4 = 0;
DELETE FROM fat3 WHERE id % 4 = 0;
UPDATE hot SET v = v + 1;
