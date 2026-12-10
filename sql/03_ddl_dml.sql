BEGIN;
SET LOCAL search_path = library, public;
INSERT INTO genres (name) VALUES ('Temporary genre');
UPDATE genres SET name = 'Temporary renamed' WHERE name = 'Temporary genre' RETURNING *;
DELETE FROM genres WHERE name = 'Temporary renamed' RETURNING *;
ROLLBACK;
