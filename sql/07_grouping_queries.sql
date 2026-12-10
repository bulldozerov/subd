SET search_path = library, public;

-- 24. Как распределились выданные экземпляры по жанрам и книгам?
-- ROLLUP строит строки книг, итоги жанров и общий итог. GROUPING отличает уровни.
SELECT g.name AS genre, b.name AS book, grouping(g.name, b.name) AS level,
       sum(i.quantity) AS copies
FROM genres g JOIN books b ON b.genre_id = g.id JOIN loan_items i ON i.book_id = b.id
GROUP BY ROLLUP(g.name, b.name) ORDER BY g.name NULLS LAST, b.name NULLS LAST;

-- 25. Сколько выдач было по месяцам и статусам?
-- ROLLUP добавляет итог каждого месяца и общий итог.
SELECT date_trunc('month', created_at)::date AS month, status,
       grouping(date_trunc('month', created_at)::date, status) AS level, count(*) AS loans
FROM loans GROUP BY ROLLUP(date_trunc('month', created_at)::date, status)
ORDER BY month NULLS LAST, status NULLS LAST;

-- 26. Сколько экземпляров выдано по жанрам и статусам?
-- CUBE рассчитывает срезы по жанру и статусу вместе и раздельно, а также общий итог.
SELECT g.name, l.status, grouping(g.name, l.status) AS level, sum(i.quantity) AS copies
FROM loan_items i JOIN loans l ON l.id = i.loan_id JOIN books b ON b.id = i.book_id
JOIN genres g ON g.id = b.genre_id GROUP BY CUBE(g.name, l.status)
ORDER BY g.name NULLS LAST, l.status NULLS LAST;

-- 27. Как распределены выдачи по читателям и статусам?
-- CUBE даёт детали и итоги для каждой оси по отдельности и для всей выборки.
SELECT u.username, l.status, grouping(u.username, l.status) AS level, count(*) AS loans
FROM loans l JOIN users u ON u.id = l.user_id
GROUP BY CUBE(u.username, l.status) ORDER BY u.username NULLS LAST, l.status NULLS LAST;

-- 28. Каков доступный фонд по жанрам и по библиотеке?
-- GROUPING SETS формирует срезы жанров и итог по фонду, включая пустые жанры.
SELECT g.name, grouping(g.name) AS level, coalesce(sum(b.available), 0) AS available
FROM genres g LEFT JOIN books b ON b.genre_id = g.id
GROUP BY GROUPING SETS ((g.name), ()) ORDER BY g.name NULLS LAST;

-- 29. Сколько экземпляров в среднем берут в разные дни недели и по разным статусам?
-- После агрегации позиций GROUPING SETS рассчитывает независимые срезы и общий средний объём выдачи.
WITH issues AS (
    SELECT l.id, extract(isodow FROM l.created_at) AS weekday, l.status, sum(i.quantity) AS copies
    FROM loans l JOIN loan_items i ON i.loan_id = l.id GROUP BY l.id
)
SELECT weekday, status, grouping(weekday, status) AS level, round(avg(copies), 2) AS avg_copies
FROM issues GROUP BY GROUPING SETS ((weekday), (status), ())
ORDER BY weekday NULLS LAST, status NULLS LAST;

-- 30. Сколько выдач и читателей по дням и неделям?
-- ROLLUP добавляет итоги недель и общий итог. DISTINCT пересчитывается для каждой группы.
SELECT date_trunc('week', created_at)::date AS week, created_at::date AS day,
       grouping(date_trunc('week', created_at)::date, created_at::date) AS level,
       count(*) AS loans, count(DISTINCT user_id) AS readers
FROM loans GROUP BY ROLLUP(date_trunc('week', created_at)::date, created_at::date)
ORDER BY week NULLS LAST, day NULLS LAST;
