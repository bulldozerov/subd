CREATE FUNCTION library.loan_copies(p_loan_id integer) RETURNS bigint
LANGUAGE sql STABLE SET search_path = library, pg_catalog AS $$
    SELECT coalesce(sum(quantity), 0)
    FROM loan_items WHERE loan_id = p_loan_id
$$;
