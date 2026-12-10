# Три аналитических отчёта

Фактические результаты PostgreSQL 18.0, полученные 10.12.2026 на исходных учебных данных.

## Какие жанры чаще всего выдавались?

~~~sql
WITH circulation AS (
    SELECT b.genre_id, sum(i.quantity) AS copies, count(DISTINCT i.loan_id) AS loans
    FROM loan_items i JOIN books b ON b.id = i.book_id GROUP BY b.genre_id
)
SELECT g.name, coalesce(c.copies, 0) AS copies, coalesce(c.loans, 0) AS loans
FROM genres g LEFT JOIN circulation c ON c.genre_id = g.id
ORDER BY copies DESC, loans DESC, g.name;
~~~

| name | copies | loans |
| --- | --- | --- |
| History | 9 | 4 |
| Science Fiction | 8 | 5 |
| Philosophy | 5 | 2 |
| Mystery | 2 | 2 |
| Classic Fiction | 1 | 1 |
| Poetry | 0 | 0 |

Больше всего экземпляров выдано в жанре History: 9 экз. в 4 выдачах.

## Какие книги лидируют по числу выданных экземпляров?

~~~sql
WITH circulation AS (
    SELECT book_id, sum(quantity) AS copies, count(*) AS loans FROM loan_items GROUP BY book_id
)
SELECT b.name, b.author, c.copies, c.loans FROM circulation c JOIN books b ON b.id = c.book_id
ORDER BY c.copies DESC, c.loans DESC, b.id LIMIT 5;
~~~

| name | author | copies | loans |
| --- | --- | --- | --- |
| The Return of Martin Guerre | Natalie Zemon Davis | 6 | 2 |
| The Myth of Sisyphus | Albert Camus | 5 | 2 |
| Dune | Frank Herbert | 4 | 3 |
| The Guns of August | Barbara W. Tuchman | 3 | 2 |
| The Left Hand of Darkness | Ursula K. Le Guin | 2 | 2 |

Лидирует The Return of Martin Guerre: 6 экз. в 2 выдачах.

## Какие читатели оформляют больше всего выдач?

~~~sql
WITH quantities AS (SELECT loan_id, sum(quantity) AS copies FROM loan_items GROUP BY loan_id)
SELECT u.username, count(*) AS loans, sum(q.copies) AS copies,
       sum(CASE WHEN l.status = 'returned' THEN 1 ELSE 0 END) AS returned
FROM users u JOIN loans l ON l.user_id = u.id JOIN quantities q ON q.loan_id = l.id
GROUP BY u.id ORDER BY loans DESC, copies DESC, u.username;
~~~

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

У reader01 больше всего выдач: 3, из них 2 уже возвращены.
