SET search_path = library, public;

-- 01. Какие доступные книги изданы в 1900–1970 годах?
-- BETWEEN ограничивает годы, AND оставляет доступные книги.
SELECT name, author, publication_year, available
FROM books WHERE publication_year BETWEEN 1900 AND 1970 AND available > 0
ORDER BY publication_year, id;

-- 02. Какие выдачи ещё открыты?
-- IN выбирает активные и просроченные выдачи.
SELECT id, user_id, status, due_on
FROM loans WHERE status IN ('issued', 'overdue') ORDER BY due_on, id;

-- 03. Какие книги найдёт читатель по слову time?
-- ILIKE выполняет поиск без учёта регистра.
SELECT id, name, author FROM books WHERE name ILIKE '%time%' ORDER BY id;

-- 04. У каких читателей отсутствует email?
-- IS NULL находит профили без почты.
SELECT username, full_name FROM users
WHERE role = 'reader' AND email IS NULL ORDER BY username;

-- 05. Какие контактные карточки можно сформировать?
-- IS NOT NULL оставляет профили с почтой. LOWER и CONCAT формируют строку контакта.
SELECT concat(full_name, ' <', lower(email), '>') AS contact FROM users
WHERE role = 'reader' AND email IS NOT NULL ORDER BY id;

-- 06. Какие книги на второй странице каталога?
-- LIMIT задаёт четыре строки, OFFSET пропускает первую страницу.
SELECT id, name, author FROM books ORDER BY name, id LIMIT 4 OFFSET 4;

-- 07. Сколько лет прошло с года издания каждой книги?
-- EXTRACT возвращает текущий год. Разность даёт возраст издания по календарным годам.
SELECT name, publication_year,
       extract(year FROM current_date)::integer - publication_year AS edition_age
FROM books ORDER BY edition_age DESC, id;

-- 08. Для каких книг доступно не более двух экземпляров?
-- CASE классифицирует доступность: 0, 1–2 и больше двух.
SELECT name, available,
       CASE WHEN available = 0 THEN 'unavailable'
            WHEN available <= 2 THEN 'low' ELSE 'available' END AS availability
FROM books ORDER BY available, id;

-- 09. Какие книги требуют проверки как старые издания или малодоступные?
-- OR включает издания до 1900 года или книги с запасом до двух экземпляров.
SELECT name, publication_year, available FROM books
WHERE publication_year < 1900 OR available <= 2 ORDER BY id;

-- 10. В какой день недели оформлены пять последних выдач?
-- ISODOW возвращает числа от 1 (понедельник) до 7 (воскресенье).
SELECT id, created_at::date AS issue_date, extract(isodow FROM created_at) AS weekday
FROM loans ORDER BY created_at DESC, id DESC LIMIT 5;
