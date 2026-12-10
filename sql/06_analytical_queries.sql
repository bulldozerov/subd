SET search_path = library, public;

-- 19. Какие книги изданы позже среднего года издания в своём жанре?
-- Коррелированный подзапрос вычисляет среднее внутри жанра текущей книги.
SELECT b.name, b.publication_year FROM books b
WHERE b.publication_year > (SELECT avg(x.publication_year) FROM books x WHERE x.genre_id = b.genre_id)
ORDER BY b.publication_year DESC, b.id;

-- 20. Какие жанры чаще всего выдавались?
-- CTE считает экземпляры и выдачи. LEFT JOIN показывает также жанры с нулевым спросом.
WITH circulation AS (
    SELECT b.genre_id, sum(i.quantity) AS copies, count(DISTINCT i.loan_id) AS loans
    FROM loan_items i JOIN books b ON b.id = i.book_id GROUP BY b.genre_id
)
SELECT g.name, coalesce(c.copies, 0) AS copies, coalesce(c.loans, 0) AS loans
FROM genres g LEFT JOIN circulation c ON c.genre_id = g.id
ORDER BY copies DESC, loans DESC, g.name;

-- 21. Какие книги лидируют по числу выданных экземпляров?
-- CTE суммирует экземпляры и считает выдачи. LIMIT оставляет пять лидеров.
WITH circulation AS (
    SELECT book_id, sum(quantity) AS copies, count(*) AS loans FROM loan_items GROUP BY book_id
)
SELECT b.name, b.author, c.copies, c.loans FROM circulation c JOIN books b ON b.id = c.book_id
ORDER BY c.copies DESC, c.loans DESC, b.id LIMIT 5;

-- 22. Какие читатели оформляют больше всего выдач?
-- CTE рассчитывает экземпляры по выдаче, SUM с CASE считает уже возвращённые выдачи.
WITH quantities AS (SELECT loan_id, sum(quantity) AS copies FROM loan_items GROUP BY loan_id)
SELECT u.username, count(*) AS loans, sum(q.copies) AS copies,
       sum(CASE WHEN l.status = 'returned' THEN 1 ELSE 0 END) AS returned
FROM users u JOIN loans l ON l.user_id = u.id JOIN quantities q ON q.loan_id = l.id
GROUP BY u.id ORDER BY loans DESC, copies DESC, u.username;

-- 23. В каких выдачах экземпляров больше среднего?
-- CTE сводит позиции к выдаче. Подзапрос рассчитывает средний объём выдачи.
WITH quantities AS (SELECT loan_id, sum(quantity) AS copies FROM loan_items GROUP BY loan_id)
SELECT loan_id, copies FROM quantities
WHERE copies > (SELECT avg(copies) FROM quantities) ORDER BY copies DESC, loan_id;
