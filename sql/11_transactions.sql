-- Run in a disposable database restored from the demo backup.
BEGIN;
SET LOCAL search_path = library, public;
SELECT available AS before_loan FROM books WHERE id = 1;
INSERT INTO loans (user_id) VALUES (2) RETURNING id AS demo_loan_id \gset
INSERT INTO loan_items VALUES (:demo_loan_id, 1, 1);
COMMIT;
SELECT library.loan_copies(:demo_loan_id) AS copies_in_loan;
SELECT available AS after_loan FROM library.books WHERE id = 1;
CALL library.change_loan_status(:demo_loan_id, 'returned');
SELECT id, status FROM library.loans WHERE id = :demo_loan_id;
SELECT available AS after_return FROM library.books WHERE id = 1;

BEGIN;
SET LOCAL search_path = library, public;
INSERT INTO loans (user_id) VALUES (2) RETURNING id AS rollback_loan_id \gset
INSERT INTO loan_items VALUES (:rollback_loan_id, 1, 1);
-- The next statement intentionally raises an error.
\set ON_ERROR_STOP off
INSERT INTO loan_items SELECT :rollback_loan_id, id, available + 1 FROM books WHERE id = 2;
\set ON_ERROR_STOP on
ROLLBACK;
SELECT NOT EXISTS (SELECT FROM library.loans WHERE id = :rollback_loan_id) AS loan_rolled_back,
       NOT EXISTS (SELECT FROM library.loan_items WHERE loan_id = :rollback_loan_id) AS items_rolled_back,
       (SELECT available FROM library.books WHERE id = 1) AS copies_after_rollback;
