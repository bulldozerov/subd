# 30 SQL-запросов

Фактические результаты PostgreSQL 18.0, полученные 10.12.2026 на исходных учебных данных.

## 01. Какие доступные книги изданы в 1900–1970 годах?

BETWEEN ограничивает годы, AND оставляет доступные книги.

~~~sql
SELECT name, author, publication_year, available
FROM books WHERE publication_year BETWEEN 1900 AND 1970 AND available > 0
ORDER BY publication_year, id;
~~~

Строк в результате: 6.

| name | author | publication_year | available |
| --- | --- | --- | --- |
| The Hound of the Baskervilles | Arthur Conan Doyle | 1902 | 6 |
| The Murder of Roger Ackroyd | Agatha Christie | 1926 | 4 |
| The Myth of Sisyphus | Albert Camus | 1942 | 5 |
| The Guns of August | Barbara W. Tuchman | 1962 | 4 |
| Dune | Frank Herbert | 1965 | 5 |
| The Left Hand of Darkness | Ursula K. Le Guin | 1969 | 5 |

## 02. Какие выдачи ещё открыты?

IN выбирает активные и просроченные выдачи.

~~~sql
SELECT id, user_id, status, due_on
FROM loans WHERE status IN ('issued', 'overdue') ORDER BY due_on, id;
~~~

Строк в результате: 4.

| id | user_id | status | due_on |
| --- | --- | --- | --- |
| 9 | 8 | overdue | 2026-12-07 |
| 10 | 9 | overdue | 2026-12-09 |
| 11 | 2 | issued | 2026-12-23 |
| 12 | 10 | issued | 2026-12-24 |

## 03. Какие книги найдёт читатель по слову time?

ILIKE выполняет поиск без учёта регистра.

~~~sql
SELECT id, name, author FROM books WHERE name ILIKE '%time%' ORDER BY id;
~~~

Строк в результате: 1.

| id | name | author |
| --- | --- | --- |
| 5 | The Time Machine | H. G. Wells |

## 04. У каких читателей отсутствует email?

IS NULL находит профили без почты.

~~~sql
SELECT username, full_name FROM users
WHERE role = 'reader' AND email IS NULL ORDER BY username;
~~~

Строк в результате: 2.

| username | full_name |
| --- | --- |
| reader05 | Aruzhan Ali |
| reader10 | Alina Dos |

## 05. Какие контактные карточки можно сформировать?

IS NOT NULL оставляет профили с почтой. LOWER и CONCAT формируют строку контакта.

~~~sql
SELECT concat(full_name, ' <', lower(email), '>') AS contact FROM users
WHERE role = 'reader' AND email IS NOT NULL ORDER BY id;
~~~

Строк в результате: 9.

| contact |
| --- |
| Amina Sadyk <reader01@example.test> |
| Dias Asan <reader02@example.test> |
| Dana Omar <reader03@example.test> |
| Arman Sapar <reader04@example.test> |
| Daniyar Bek <reader06@example.test> |
| Aigerim Orda <reader07@example.test> |
| Alikhan Nur <reader08@example.test> |
| Saule Imran <reader09@example.test> |
| Timur Oraz <reader11@example.test> |

## 06. Какие книги на второй странице каталога?

LIMIT задаёт четыре строки, OFFSET пропускает первую страницу.

~~~sql
SELECT id, name, author FROM books ORDER BY name, id LIMIT 4 OFFSET 4;
~~~

Строк в результате: 4.

| id | name | author |
| --- | --- | --- |
| 6 | The Hound of the Baskervilles | Arthur Conan Doyle |
| 4 | The Left Hand of Darkness | Ursula K. Le Guin |
| 7 | The Murder of Roger Ackroyd | Agatha Christie |
| 10 | The Myth of Sisyphus | Albert Camus |

## 07. Сколько лет прошло с года издания каждой книги?

EXTRACT возвращает текущий год. Разность даёт возраст издания по календарным годам.

~~~sql
SELECT name, publication_year,
       extract(year FROM current_date)::integer - publication_year AS edition_age
FROM books ORDER BY edition_age DESC, id;
~~~

Строк в результате: 12.

| name | publication_year | edition_age |
| --- | --- | --- |
| Pride and Prejudice | 1813 | 213 |
| Jane Eyre | 1847 | 179 |
| The Time Machine | 1895 | 131 |
| The Hound of the Baskervilles | 1902 | 124 |
| The Murder of Roger Ackroyd | 1926 | 100 |
| The Myth of Sisyphus | 1942 | 84 |
| The Guns of August | 1962 | 64 |
| Dune | 1965 | 61 |
| The Left Hand of Darkness | 1969 | 57 |
| The Return of Martin Guerre | 1983 | 43 |
| The Republic | 2007 | 19 |
| The Silk Roads | 2015 | 11 |

## 08. Для каких книг доступно не более двух экземпляров?

CASE классифицирует доступность: 0, 1–2 и больше двух.

~~~sql
SELECT name, available,
       CASE WHEN available = 0 THEN 'unavailable'
            WHEN available <= 2 THEN 'low' ELSE 'available' END AS availability
FROM books ORDER BY available, id;
~~~

Строк в результате: 12.

| name | available | availability |
| --- | --- | --- |
| The Silk Roads | 0 | unavailable |
| The Republic | 2 | low |
| The Murder of Roger Ackroyd | 4 | available |
| The Guns of August | 4 | available |
| Jane Eyre | 5 | available |
| Dune | 5 | available |
| The Left Hand of Darkness | 5 | available |
| The Time Machine | 5 | available |
| The Myth of Sisyphus | 5 | available |
| The Hound of the Baskervilles | 6 | available |
| The Return of Martin Guerre | 7 | available |
| Pride and Prejudice | 8 | available |

## 09. Какие книги требуют проверки как старые издания или малодоступные?

OR включает издания до 1900 года или книги с запасом до двух экземпляров.

~~~sql
SELECT name, publication_year, available FROM books
WHERE publication_year < 1900 OR available <= 2 ORDER BY id;
~~~

Строк в результате: 5.

| name | publication_year | available |
| --- | --- | --- |
| Pride and Prejudice | 1813 | 8 |
| Jane Eyre | 1847 | 5 |
| The Time Machine | 1895 | 5 |
| The Republic | 2007 | 2 |
| The Silk Roads | 2015 | 0 |

## 10. В какой день недели оформлены пять последних выдач?

ISODOW возвращает числа от 1 (понедельник) до 7 (воскресенье).

~~~sql
SELECT id, created_at::date AS issue_date, extract(isodow FROM created_at) AS weekday
FROM loans ORDER BY created_at DESC, id DESC LIMIT 5;
~~~

Строк в результате: 5.

| id | issue_date | weekday |
| --- | --- | --- |
| 12 | 2026-12-10 | 4 |
| 11 | 2026-12-09 | 3 |
| 10 | 2026-12-08 | 2 |
| 9 | 2026-12-06 | 7 |
| 8 | 2026-12-04 | 5 |

## 11. Какие книги вошли в первые три выдачи?

INNER JOIN подставляет название книги в каждую позицию.

~~~sql
SELECT i.loan_id, b.name, i.quantity
FROM loan_items i INNER JOIN books b ON b.id = i.book_id
WHERE i.loan_id <= 3 ORDER BY i.loan_id, b.id;
~~~

Строк в результате: 4.

| loan_id | name | quantity |
| --- | --- | --- |
| 1 | Pride and Prejudice | 1 |
| 1 | Dune | 1 |
| 2 | The Left Hand of Darkness | 1 |
| 3 | The Myth of Sisyphus | 3 |

## 12. Сколько выдач у каждого читателя?

LEFT JOIN сохраняет читателей без выдач. COUNT по ключу выдачи даёт для них ноль.

~~~sql
SELECT u.username, count(l.id) AS loans
FROM users u LEFT JOIN loans l ON l.user_id = u.id
WHERE u.role = 'reader' GROUP BY u.id ORDER BY loans DESC, u.username;
~~~

Строк в результате: 11.

| username | loans |
| --- | --- |
| reader01 | 3 |
| reader02 | 2 |
| reader03 | 1 |
| reader04 | 1 |
| reader05 | 1 |
| reader06 | 1 |
| reader07 | 1 |
| reader08 | 1 |
| reader09 | 1 |
| reader10 | 0 |
| reader11 | 0 |

## 13. Какие годы издания представлены в каждом жанре?

RIGHT JOIN сохраняет пустой жанр, MIN и MAX показывают крайние годы издания.

~~~sql
SELECT g.name, count(b.id) AS titles, min(b.publication_year), max(b.publication_year)
FROM books b RIGHT JOIN genres g ON g.id = b.genre_id GROUP BY g.id ORDER BY g.id;
~~~

Строк в результате: 6.

| name | titles | min | max |
| --- | --- | --- | --- |
| Classic Fiction | 2 | 1813 | 1847 |
| Science Fiction | 3 | 1895 | 1969 |
| Mystery | 2 | 1902 | 1926 |
| History | 3 | 1962 | 2015 |
| Philosophy | 2 | 1942 | 2007 |
| Poetry | 0 | NULL | NULL |

## 14. Какие книги выдавались или есть в списках выдачи?

FULL OUTER JOIN сохраняет книги из каждого из двух наборов, включая книги только из одного набора.

~~~sql
SELECT b.name, coalesce(h.copies, 0) AS issued, coalesce(q.copies, 0) AS requested
FROM (SELECT book_id, sum(quantity) AS copies FROM loan_items GROUP BY book_id) h
FULL OUTER JOIN
     (SELECT book_id, sum(quantity) AS copies FROM reading_list_items GROUP BY book_id) q
     ON q.book_id = h.book_id
JOIN books b ON b.id = coalesce(h.book_id, q.book_id)
ORDER BY b.id;
~~~

Строк в результате: 11.

| name | issued | requested |
| --- | --- | --- |
| Pride and Prejudice | 1 | 0 |
| Jane Eyre | 0 | 1 |
| Dune | 4 | 3 |
| The Left Hand of Darkness | 2 | 1 |
| The Time Machine | 2 | 1 |
| The Hound of the Baskervilles | 1 | 1 |
| The Murder of Roger Ackroyd | 1 | 1 |
| The Guns of August | 3 | 1 |
| The Return of Martin Guerre | 6 | 2 |
| The Myth of Sisyphus | 5 | 3 |
| The Republic | 0 | 1 |

## 15. Сколько выдач каждого статуса оформлено за последние три дня?

CROSS JOIN строит все сочетания дат и статусов. LEFT JOIN оставляет нулевые сочетания.

~~~sql
SELECT d.day::date, s.status, count(l.id) AS loans
FROM generate_series(current_date - 2, current_date, interval '1 day') AS d(day)
CROSS JOIN (VALUES ('issued'), ('overdue'), ('returned')) s(status)
LEFT JOIN loans l ON l.created_at::date = d.day::date AND l.status = s.status
GROUP BY d.day, s.status ORDER BY d.day, s.status;
~~~

Строк в результате: 9.

| day | status | loans |
| --- | --- | --- |
| 2026-12-08 | issued | 0 |
| 2026-12-08 | overdue | 1 |
| 2026-12-08 | returned | 0 |
| 2026-12-09 | issued | 1 |
| 2026-12-09 | overdue | 0 |
| 2026-12-09 | returned | 0 |
| 2026-12-10 | issued | 1 |
| 2026-12-10 | overdue | 0 |
| 2026-12-10 | returned | 0 |

## 16. Какие жанры брали как минимум два разных читателя?

HAVING отбирает группы по числу уникальных читателей. SUM показывает экземпляры.

~~~sql
SELECT g.name, count(DISTINCT l.user_id) AS readers, sum(i.quantity) AS copies
FROM genres g JOIN books b ON b.genre_id = g.id
JOIN loan_items i ON i.book_id = b.id JOIN loans l ON l.id = i.loan_id
GROUP BY g.id HAVING count(DISTINCT l.user_id) >= 2 ORDER BY copies DESC, g.name;
~~~

Строк в результате: 4.

| name | readers | copies |
| --- | --- | --- |
| History | 4 | 9 |
| Science Fiction | 4 | 8 |
| Philosophy | 2 | 5 |
| Mystery | 2 | 2 |

## 17. Какие сочетания интересов и выдач есть у активных читателей?

UNION объединяет уникальных читателей из текущих выдач и списков. UNION ALL сохраняет обе метки активности, включая возврат книги.

~~~sql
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
~~~

Строк в результате: 19.

| username | kind |
| --- | --- |
| reader01 | list |
| reader01 | loan |
| reader02 | list |
| reader02 | loan |
| reader03 | list |
| reader03 | loan |
| reader04 | list |
| reader04 | loan |
| reader05 | list |
| reader05 | loan |
| reader06 | list |
| reader06 | loan |
| reader07 | list |
| reader07 | loan |
| reader08 | list |
| reader08 | loan |
| reader09 | list |
| reader09 | loan |
| reader10 | list |

## 18. Какие книги есть в списках и уже выдавались, а какие пока лишь в списках?

INTERSECT находит пересечение, EXCEPT выделяет книги без истории выдач.

~~~sql
WITH wanted AS (SELECT book_id FROM reading_list_items), issued AS (SELECT book_id FROM loan_items)
SELECT name, 'both' AS activity FROM books
WHERE id IN (SELECT * FROM wanted INTERSECT SELECT * FROM issued)
UNION ALL SELECT name, 'list_only' FROM books
WHERE id IN (SELECT * FROM wanted EXCEPT SELECT * FROM issued)
ORDER BY activity, name;
~~~

Строк в результате: 10.

| name | activity |
| --- | --- |
| Dune | both |
| The Guns of August | both |
| The Hound of the Baskervilles | both |
| The Left Hand of Darkness | both |
| The Murder of Roger Ackroyd | both |
| The Myth of Sisyphus | both |
| The Return of Martin Guerre | both |
| The Time Machine | both |
| Jane Eyre | list_only |
| The Republic | list_only |

## 19. Какие книги изданы позже среднего года издания в своём жанре?

Коррелированный подзапрос вычисляет среднее внутри жанра текущей книги.

~~~sql
SELECT b.name, b.publication_year FROM books b
WHERE b.publication_year > (SELECT avg(x.publication_year) FROM books x WHERE x.genre_id = b.genre_id)
ORDER BY b.publication_year DESC, b.id;
~~~

Строк в результате: 6.

| name | publication_year |
| --- | --- |
| The Silk Roads | 2015 |
| The Republic | 2007 |
| The Left Hand of Darkness | 1969 |
| Dune | 1965 |
| The Murder of Roger Ackroyd | 1926 |
| Jane Eyre | 1847 |

## 20. Какие жанры чаще всего выдавались?

CTE считает экземпляры и выдачи. LEFT JOIN показывает также жанры с нулевым спросом.

~~~sql
WITH circulation AS (
    SELECT b.genre_id, sum(i.quantity) AS copies, count(DISTINCT i.loan_id) AS loans
    FROM loan_items i JOIN books b ON b.id = i.book_id GROUP BY b.genre_id
)
SELECT g.name, coalesce(c.copies, 0) AS copies, coalesce(c.loans, 0) AS loans
FROM genres g LEFT JOIN circulation c ON c.genre_id = g.id
ORDER BY copies DESC, loans DESC, g.name;
~~~

Строк в результате: 6.

| name | copies | loans |
| --- | --- | --- |
| History | 9 | 4 |
| Science Fiction | 8 | 5 |
| Philosophy | 5 | 2 |
| Mystery | 2 | 2 |
| Classic Fiction | 1 | 1 |
| Poetry | 0 | 0 |

## 21. Какие книги лидируют по числу выданных экземпляров?

CTE суммирует экземпляры и считает выдачи. LIMIT оставляет пять лидеров.

~~~sql
WITH circulation AS (
    SELECT book_id, sum(quantity) AS copies, count(*) AS loans FROM loan_items GROUP BY book_id
)
SELECT b.name, b.author, c.copies, c.loans FROM circulation c JOIN books b ON b.id = c.book_id
ORDER BY c.copies DESC, c.loans DESC, b.id LIMIT 5;
~~~

Строк в результате: 5.

| name | author | copies | loans |
| --- | --- | --- | --- |
| The Return of Martin Guerre | Natalie Zemon Davis | 6 | 2 |
| The Myth of Sisyphus | Albert Camus | 5 | 2 |
| Dune | Frank Herbert | 4 | 3 |
| The Guns of August | Barbara W. Tuchman | 3 | 2 |
| The Left Hand of Darkness | Ursula K. Le Guin | 2 | 2 |

## 22. Какие читатели оформляют больше всего выдач?

CTE рассчитывает экземпляры по выдаче, SUM с CASE считает уже возвращённые выдачи.

~~~sql
WITH quantities AS (SELECT loan_id, sum(quantity) AS copies FROM loan_items GROUP BY loan_id)
SELECT u.username, count(*) AS loans, sum(q.copies) AS copies,
       sum(CASE WHEN l.status = 'returned' THEN 1 ELSE 0 END) AS returned
FROM users u JOIN loans l ON l.user_id = u.id JOIN quantities q ON q.loan_id = l.id
GROUP BY u.id ORDER BY loans DESC, copies DESC, u.username;
~~~

Строк в результате: 9.

| username | loans | copies | returned |
| --- | --- | --- | --- |
| reader01 | 3 | 6 | 2 |
| reader02 | 2 | 3 | 2 |
| reader05 | 1 | 4 | 1 |
| reader09 | 1 | 4 | 0 |
| reader04 | 1 | 2 | 1 |
| reader07 | 1 | 2 | 0 |
| reader08 | 1 | 2 | 0 |
| reader03 | 1 | 1 | 1 |
| reader06 | 1 | 1 | 1 |

## 23. В каких выдачах экземпляров больше среднего?

CTE сводит позиции к выдаче. Подзапрос рассчитывает средний объём выдачи.

~~~sql
WITH quantities AS (SELECT loan_id, sum(quantity) AS copies FROM loan_items GROUP BY loan_id)
SELECT loan_id, copies FROM quantities
WHERE copies > (SELECT avg(copies) FROM quantities) ORDER BY copies DESC, loan_id;
~~~

Строк в результате: 3.

| loan_id | copies |
| --- | --- |
| 6 | 4 |
| 12 | 4 |
| 3 | 3 |

## 24. Как распределились выданные экземпляры по жанрам и книгам?

ROLLUP строит строки книг, итоги жанров и общий итог. GROUPING отличает уровни.

~~~sql
SELECT g.name AS genre, b.name AS book, grouping(g.name, b.name) AS level,
       sum(i.quantity) AS copies
FROM genres g JOIN books b ON b.genre_id = g.id JOIN loan_items i ON i.book_id = b.id
GROUP BY ROLLUP(g.name, b.name) ORDER BY g.name NULLS LAST, b.name NULLS LAST;
~~~

Строк в результате: 15.

| genre | book | level | copies |
| --- | --- | --- | --- |
| Classic Fiction | Pride and Prejudice | 0 | 1 |
| Classic Fiction | NULL | 1 | 1 |
| History | The Guns of August | 0 | 3 |
| History | The Return of Martin Guerre | 0 | 6 |
| History | NULL | 1 | 9 |
| Mystery | The Hound of the Baskervilles | 0 | 1 |
| Mystery | The Murder of Roger Ackroyd | 0 | 1 |
| Mystery | NULL | 1 | 2 |
| Philosophy | The Myth of Sisyphus | 0 | 5 |
| Philosophy | NULL | 1 | 5 |
| Science Fiction | Dune | 0 | 4 |
| Science Fiction | The Left Hand of Darkness | 0 | 2 |
| Science Fiction | The Time Machine | 0 | 2 |
| Science Fiction | NULL | 1 | 8 |
| NULL | NULL | 3 | 25 |

## 25. Сколько выдач было по месяцам и статусам?

ROLLUP добавляет итог каждого месяца и общий итог.

~~~sql
SELECT date_trunc('month', created_at)::date AS month, status,
       grouping(date_trunc('month', created_at)::date, status) AS level, count(*) AS loans
FROM loans GROUP BY ROLLUP(date_trunc('month', created_at)::date, status)
ORDER BY month NULLS LAST, status NULLS LAST;
~~~

Строк в результате: 9.

| month | status | level | loans |
| --- | --- | --- | --- |
| 2026-10-01 | returned | 0 | 1 |
| 2026-10-01 | NULL | 1 | 1 |
| 2026-11-01 | returned | 0 | 5 |
| 2026-11-01 | NULL | 1 | 5 |
| 2026-12-01 | issued | 0 | 2 |
| 2026-12-01 | overdue | 0 | 2 |
| 2026-12-01 | returned | 0 | 2 |
| 2026-12-01 | NULL | 1 | 6 |
| NULL | NULL | 3 | 12 |

## 26. Сколько экземпляров выдано по жанрам и статусам?

CUBE рассчитывает срезы по жанру и статусу вместе и раздельно, а также общий итог.

~~~sql
SELECT g.name, l.status, grouping(g.name, l.status) AS level, sum(i.quantity) AS copies
FROM loan_items i JOIN loans l ON l.id = i.loan_id JOIN books b ON b.id = i.book_id
JOIN genres g ON g.id = b.genre_id GROUP BY CUBE(g.name, l.status)
ORDER BY g.name NULLS LAST, l.status NULLS LAST;
~~~

Строк в результате: 19.

| name | status | level | copies |
| --- | --- | --- | --- |
| Classic Fiction | returned | 0 | 1 |
| Classic Fiction | NULL | 1 | 1 |
| History | issued | 0 | 1 |
| History | overdue | 0 | 2 |
| History | returned | 0 | 6 |
| History | NULL | 1 | 9 |
| Mystery | returned | 0 | 2 |
| Mystery | NULL | 1 | 2 |
| Philosophy | issued | 0 | 2 |
| Philosophy | returned | 0 | 3 |
| Philosophy | NULL | 1 | 5 |
| Science Fiction | issued | 0 | 2 |
| Science Fiction | overdue | 0 | 2 |
| Science Fiction | returned | 0 | 4 |
| Science Fiction | NULL | 1 | 8 |
| NULL | issued | 2 | 5 |
| NULL | overdue | 2 | 4 |
| NULL | returned | 2 | 16 |
| NULL | NULL | 3 | 25 |

## 27. Как распределены выдачи по читателям и статусам?

CUBE даёт детали и итоги для каждой оси по отдельности и для всей выборки.

~~~sql
SELECT u.username, l.status, grouping(u.username, l.status) AS level, count(*) AS loans
FROM loans l JOIN users u ON u.id = l.user_id
GROUP BY CUBE(u.username, l.status) ORDER BY u.username NULLS LAST, l.status NULLS LAST;
~~~

Строк в результате: 23.

| username | status | level | loans |
| --- | --- | --- | --- |
| reader01 | issued | 0 | 1 |
| reader01 | returned | 0 | 2 |
| reader01 | NULL | 1 | 3 |
| reader02 | returned | 0 | 2 |
| reader02 | NULL | 1 | 2 |
| reader03 | returned | 0 | 1 |
| reader03 | NULL | 1 | 1 |
| reader04 | returned | 0 | 1 |
| reader04 | NULL | 1 | 1 |
| reader05 | returned | 0 | 1 |
| reader05 | NULL | 1 | 1 |
| reader06 | returned | 0 | 1 |
| reader06 | NULL | 1 | 1 |
| reader07 | overdue | 0 | 1 |
| reader07 | NULL | 1 | 1 |
| reader08 | overdue | 0 | 1 |
| reader08 | NULL | 1 | 1 |
| reader09 | issued | 0 | 1 |
| reader09 | NULL | 1 | 1 |
| NULL | issued | 2 | 2 |
| NULL | overdue | 2 | 2 |
| NULL | returned | 2 | 8 |
| NULL | NULL | 3 | 12 |

## 28. Каков доступный фонд по жанрам и по библиотеке?

GROUPING SETS формирует срезы жанров и итог по фонду, включая пустые жанры.

~~~sql
SELECT g.name, grouping(g.name) AS level, coalesce(sum(b.available), 0) AS available
FROM genres g LEFT JOIN books b ON b.genre_id = g.id
GROUP BY GROUPING SETS ((g.name), ()) ORDER BY g.name NULLS LAST;
~~~

Строк в результате: 7.

| name | level | available |
| --- | --- | --- |
| Classic Fiction | 0 | 13 |
| History | 0 | 11 |
| Mystery | 0 | 10 |
| Philosophy | 0 | 7 |
| Poetry | 0 | 0 |
| Science Fiction | 0 | 15 |
| NULL | 1 | 56 |

## 29. Сколько экземпляров в среднем берут в разные дни недели и по разным статусам?

После агрегации позиций GROUPING SETS рассчитывает независимые срезы и общий средний объём выдачи.

~~~sql
WITH issues AS (
    SELECT l.id, extract(isodow FROM l.created_at) AS weekday, l.status, sum(i.quantity) AS copies
    FROM loans l JOIN loan_items i ON i.loan_id = l.id GROUP BY l.id
)
SELECT weekday, status, grouping(weekday, status) AS level, round(avg(copies), 2) AS avg_copies
FROM issues GROUP BY GROUPING SETS ((weekday), (status), ())
ORDER BY weekday NULLS LAST, status NULLS LAST;
~~~

Строк в результате: 10.

| weekday | status | level | avg_copies |
| --- | --- | --- | --- |
| 1 | NULL | 1 | 2.00 |
| 2 | NULL | 1 | 1.33 |
| 3 | NULL | 1 | 1.50 |
| 4 | NULL | 1 | 4.00 |
| 5 | NULL | 1 | 1.50 |
| 7 | NULL | 1 | 3.00 |
| NULL | issued | 2 | 2.50 |
| NULL | overdue | 2 | 2.00 |
| NULL | returned | 2 | 2.00 |
| NULL | NULL | 3 | 2.08 |

## 30. Сколько выдач и читателей по дням и неделям?

ROLLUP добавляет итоги недель и общий итог. DISTINCT пересчитывается для каждой группы.

~~~sql
SELECT date_trunc('week', created_at)::date AS week, created_at::date AS day,
       grouping(date_trunc('week', created_at)::date, created_at::date) AS level,
       count(*) AS loans, count(DISTINCT user_id) AS readers
FROM loans GROUP BY ROLLUP(date_trunc('week', created_at)::date, created_at::date)
ORDER BY week NULLS LAST, day NULLS LAST;
~~~

Строк в результате: 19.

| week | day | level | loans | readers |
| --- | --- | --- | --- | --- |
| 2026-10-26 | 2026-10-26 | 0 | 1 | 1 |
| 2026-10-26 | NULL | 1 | 1 | 1 |
| 2026-11-02 | 2026-11-06 | 0 | 1 | 1 |
| 2026-11-02 | NULL | 1 | 1 | 1 |
| 2026-11-09 | 2026-11-15 | 0 | 1 | 1 |
| 2026-11-09 | NULL | 1 | 1 | 1 |
| 2026-11-23 | 2026-11-24 | 0 | 1 | 1 |
| 2026-11-23 | 2026-11-25 | 0 | 1 | 1 |
| 2026-11-23 | 2026-11-29 | 0 | 1 | 1 |
| 2026-11-23 | NULL | 1 | 3 | 3 |
| 2026-11-30 | 2026-12-01 | 0 | 1 | 1 |
| 2026-11-30 | 2026-12-04 | 0 | 1 | 1 |
| 2026-11-30 | 2026-12-06 | 0 | 1 | 1 |
| 2026-11-30 | NULL | 1 | 3 | 3 |
| 2026-12-07 | 2026-12-08 | 0 | 1 | 1 |
| 2026-12-07 | 2026-12-09 | 0 | 1 | 1 |
| 2026-12-07 | 2026-12-10 | 0 | 1 | 1 |
| 2026-12-07 | NULL | 1 | 3 | 3 |
| NULL | NULL | 3 | 12 | 9 |
