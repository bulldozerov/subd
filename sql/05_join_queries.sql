SET search_path = library, public;

-- 11. Какие книги вошли в первые три выдачи?
-- INNER JOIN подставляет название книги в каждую позицию.
SELECT i.loan_id, b.name, i.quantity
FROM loan_items i INNER JOIN books b ON b.id = i.book_id
WHERE i.loan_id <= 3 ORDER BY i.loan_id, b.id;

-- 12. Сколько выдач у каждого читателя?
-- LEFT JOIN сохраняет читателей без выдач. COUNT по ключу выдачи даёт для них ноль.
SELECT u.username, count(l.id) AS loans
FROM users u LEFT JOIN loans l ON l.user_id = u.id
WHERE u.role = 'reader' GROUP BY u.id ORDER BY loans DESC, u.username;

-- 13. Какие годы издания представлены в каждом жанре?
-- RIGHT JOIN сохраняет пустой жанр, MIN и MAX показывают крайние годы издания.
SELECT g.name, count(b.id) AS titles, min(b.publication_year), max(b.publication_year)
FROM books b RIGHT JOIN genres g ON g.id = b.genre_id GROUP BY g.id ORDER BY g.id;

-- 14. Какие книги выдавались или есть в списках выдачи?
-- FULL OUTER JOIN сохраняет книги из каждого из двух наборов, включая книги только из одного набора.
SELECT b.name, coalesce(h.copies, 0) AS issued, coalesce(q.copies, 0) AS requested
FROM (SELECT book_id, sum(quantity) AS copies FROM loan_items GROUP BY book_id) h
FULL OUTER JOIN
     (SELECT book_id, sum(quantity) AS copies FROM reading_list_items GROUP BY book_id) q
     ON q.book_id = h.book_id
JOIN books b ON b.id = coalesce(h.book_id, q.book_id)
ORDER BY b.id;

-- 15. Сколько выдач каждого статуса оформлено за последние три дня?
-- CROSS JOIN строит все сочетания дат и статусов. LEFT JOIN оставляет нулевые сочетания.
SELECT d.day::date, s.status, count(l.id) AS loans
FROM generate_series(current_date - 2, current_date, interval '1 day') AS d(day)
CROSS JOIN (VALUES ('issued'), ('overdue'), ('returned')) s(status)
LEFT JOIN loans l ON l.created_at::date = d.day::date AND l.status = s.status
GROUP BY d.day, s.status ORDER BY d.day, s.status;

-- 16. Какие жанры брали как минимум два разных читателя?
-- HAVING отбирает группы по числу уникальных читателей. SUM показывает экземпляры.
SELECT g.name, count(DISTINCT l.user_id) AS readers, sum(i.quantity) AS copies
FROM genres g JOIN books b ON b.genre_id = g.id
JOIN loan_items i ON i.book_id = b.id JOIN loans l ON l.id = i.loan_id
GROUP BY g.id HAVING count(DISTINCT l.user_id) >= 2 ORDER BY copies DESC, g.name;

-- 17. Какие сочетания интересов и выдач есть у активных читателей?
-- UNION объединяет уникальных читателей из текущих выдач и списков. UNION ALL сохраняет обе метки активности, включая возврат книги.
WITH active AS (
    SELECT user_id FROM loans WHERE status <> 'returned'
    UNION SELECT r.user_id FROM reading_lists r JOIN reading_list_items i ON i.list_id = r.id
), activity AS (
    SELECT DISTINCT user_id, 'loan' AS kind FROM loans
    UNION ALL
    SELECT DISTINCT r.user_id, 'list' FROM reading_lists r JOIN reading_list_items i ON i.list_id = r.id
)
SELECT u.username, a.kind FROM active x JOIN users u ON u.id = x.user_id
JOIN activity a ON a.user_id = u.id ORDER BY u.username, a.kind;

-- 18. Какие книги есть в списках и уже выдавались, а какие пока лишь в списках?
-- INTERSECT находит пересечение, EXCEPT выделяет книги без истории выдач.
WITH wanted AS (SELECT book_id FROM reading_list_items), issued AS (SELECT book_id FROM loan_items)
SELECT name, 'both' AS activity FROM books
WHERE id IN (SELECT * FROM wanted INTERSECT SELECT * FROM issued)
UNION ALL SELECT name, 'list_only' FROM books
WHERE id IN (SELECT * FROM wanted EXCEPT SELECT * FROM issued)
ORDER BY activity, name;
