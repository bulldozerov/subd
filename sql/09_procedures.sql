CREATE PROCEDURE library.change_loan_status(p_loan_id integer, p_status text)
LANGUAGE plpgsql SET search_path = library, pg_catalog AS $$
DECLARE
    previous_status text;
    deadline date;
BEGIN
    SELECT status, due_on INTO previous_status, deadline
    FROM loans WHERE id = p_loan_id FOR UPDATE;

    IF NOT FOUND OR previous_status = 'returned' THEN
        RAISE EXCEPTION 'Loan is missing or already returned';
    END IF;

    IF p_status = 'overdue' AND deadline >= CURRENT_DATE THEN
        RAISE EXCEPTION 'Loan deadline has not passed';
    END IF;

    IF p_status = 'returned' THEN
        PERFORM b.id FROM books b JOIN loan_items i ON b.id = i.book_id
        WHERE i.loan_id = p_loan_id ORDER BY b.id FOR UPDATE OF b;

        UPDATE books b SET available = b.available + i.quantity
        FROM loan_items i WHERE i.loan_id = p_loan_id AND i.book_id = b.id;
    END IF;

    UPDATE loans SET status = p_status WHERE id = p_loan_id;
END;
$$;
