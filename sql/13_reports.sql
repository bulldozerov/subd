SET search_path = library, public;

-- Какие жанры чаще всего выдавались?
WITH circulation AS (
    SELECT b.genre_id, sum(i.quantity) AS copies, count(DISTINCT i.loan_id) AS loans
    FROM loan_items i JOIN books b ON b.id = i.book_id GROUP BY b.genre_id
)
SELECT g.name, coalesce(c.copies, 0) AS copies, coalesce(c.loans, 0) AS loans
FROM genres g LEFT JOIN circulation c ON c.genre_id = g.id
ORDER BY copies DESC, loans DESC, g.name;

-- Какие книги лидируют по числу выданных экземпляров?
WITH circulation AS (
    SELECT book_id, sum(quantity) AS copies, count(*) AS loans FROM loan_items GROUP BY book_id
)
SELECT b.name, b.author, c.copies, c.loans FROM circulation c JOIN books b ON b.id = c.book_id
ORDER BY c.copies DESC, c.loans DESC, b.id LIMIT 5;

-- Какие читатели оформляют больше всего выдач?
WITH quantities AS (SELECT loan_id, sum(quantity) AS copies FROM loan_items GROUP BY loan_id)
SELECT u.username, count(*) AS loans, sum(q.copies) AS copies,
       sum(CASE WHEN l.status = 'returned' THEN 1 ELSE 0 END) AS returned
FROM users u JOIN loans l ON l.user_id = u.id JOIN quantities q ON q.loan_id = l.id
GROUP BY u.id ORDER BY loans DESC, copies DESC, u.username;
