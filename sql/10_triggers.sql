CREATE FUNCTION library.reserve_copies() RETURNS trigger
LANGUAGE plpgsql SET search_path = library, pg_catalog AS $$
BEGIN
    PERFORM 1 FROM loans WHERE id = NEW.loan_id AND status <> 'returned' FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Loan is missing or already returned';
    END IF;
    UPDATE books SET available = available - NEW.quantity
    WHERE id = NEW.book_id AND available >= NEW.quantity;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Insufficient copies for book %', NEW.book_id;
    END IF;
    RETURN NEW;
END;
$$;
CREATE TRIGGER reserve_copies BEFORE INSERT ON library.loan_items
FOR EACH ROW EXECUTE FUNCTION library.reserve_copies();
