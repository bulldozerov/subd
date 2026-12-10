# Нормализация данных библиотеки

## UNF → 1НФ

Исходная запись выдачи №1 хранит имя Amina Sadyk, срок возврата и группу книг `[{Pride and Prejudice, 1}, {Dune, 1}]`. В исходной выгрузке номер выдачи идентифицирует запись. Внешних ключей ещё нет. По списку в одном поле неудобно вести учёт экземпляров.

В 1НФ каждая строка описывает одну книгу из выдачи. PK `(loan_id, book_id)`. Каждая величина атомарна. Внешних ключей пока нет, поскольку родительские таблицы ещё не выделены.

| loan_id | user_id | Читатель | book_id | Книга | genre_id | Жанр | quantity |
|---:|---:|---|---:|---|---:|---|---:|
| 1 | 2 | Amina Sadyk | 1 | Pride and Prejudice | 1 | Classic Fiction | 1 |
| 1 | 2 | Amina Sadyk | 3 | Dune | 2 | Science Fiction | 1 |

В рабочем примере плоская таблица также повторяет даты, статус, атрибуты читателя, автора, год издания и доступное количество.

## 1НФ → 2НФ

Часть колонок зависит от одной составляющей ключа. `loan_id → user_id, created_at, due_on, status`, а через пользователя — данные читателя. `book_id → name, author, publication_year, genre_id, available`, а через жанр — его название. Полный ключ определяет `quantity`.

- `loans_2nf(loan_id PK, created_at, due_on, status, user_id, username, full_name, email, role, password_hash)`.
- `books_2nf(book_id PK, name, author, publication_year, genre_id, genre_name, available)`.
- `loan_items(loan_id PK/FK → loans_2nf, book_id PK/FK → books_2nf, quantity)`.

Для выдачи №1 дата и статус сохраняются один раз. Dune имеет одну карточку доступности, хотя книга встречается в нескольких выдачах.

## 2НФ → 3НФ

Цепочки `loan_id → user_id → username, full_name, email, role, password_hash` и `book_id → genre_id → genre_name` дают транзитивные зависимости. Имя Amina повторялось бы в выдачах №1, №3 и №11. Название Science Fiction повторялось бы в карточках Dune, The Left Hand of Darkness и The Time Machine.

- `users(id PK, username UNIQUE, password_hash, full_name, email UNIQUE, role)`.
- `genres(id PK, name UNIQUE)`.
- `loans(id PK, user_id FK → users, created_at, due_on, status)`.
- `books(id PK, genre_id FK → genres, name, author, publication_year, available)`. Тройка `(name, author, publication_year)` — альтернативный ключ издания.
- `loan_items(loan_id PK/FK → loans, book_id PK/FK → books, quantity)`.
- `reading_lists(id PK, user_id UNIQUE FK → users)`.
- `reading_list_items(list_id PK/FK → reading_lists, book_id PK/FK → books, quantity)`.

Список выдачи использует тот же принцип: ключ позиции определяет количество, а карточка книги содержит реквизиты издания. Автор хранится одним полем как имя, отображаемое в каталоге. Отдельные сведения об авторе системе для учёта выдач не нужны.

**Вставка.** Жанр Poetry можно создать до появления первой книги. Читатель может иметь профиль без выдач.

**Обновление.** Контакты Amina меняются в одной строке. Переименование Science Fiction обновляет одну строку справочника.

**Удаление.** Удаление элемента списка не затрагивает издание или профиль. FK блокирует удаление книги с историей выдач.
