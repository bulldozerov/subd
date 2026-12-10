DO $$
BEGIN
    IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'catalog_reader') THEN
        CREATE ROLE catalog_reader NOLOGIN;
    END IF;
END;
$$;
GRANT USAGE ON SCHEMA library TO catalog_reader;
GRANT SELECT ON library.genres, library.books TO catalog_reader;
GRANT UPDATE ON library.books TO catalog_reader;
SELECT has_table_privilege('catalog_reader', 'library.books', 'UPDATE') AS before_revoke;
REVOKE UPDATE ON library.books FROM catalog_reader;
SELECT has_table_privilege('catalog_reader', 'library.books', 'SELECT') AS can_read,
       has_table_privilege('catalog_reader', 'library.books', 'UPDATE') AS can_update;
REVOKE EXECUTE ON ALL ROUTINES IN SCHEMA library FROM PUBLIC;
