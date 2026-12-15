# Library Management System

Учебная система библиотеки на PostgreSQL и Streamlit. Читатель ищет книги, составляет список и подтверждает выдачу. Библиотекарь ведёт каталог, отмечает просрочку или возврат и просматривает Dashboard. Psycopg 3 выполняет параметризованные SQL-запросы. Pandas передаёт данные графикам Plotly.

## Установка и настройка

Нужны Python 3.12, PostgreSQL 18 и утилиты `createdb`, `psql`, `pg_restore` в PATH. Из корня проекта:

```powershell
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
Copy-Item .env.example .env
```

Укажите в `.env` адрес и учётные данные PostgreSQL. Команды ниже используют владельца учебной базы `postgres`. Закодируйте специальные символы пароля, если указываете его в URL.

### Создание из SQL

```powershell
createdb -h localhost -U postgres library_project
foreach ($number in '01','08','09','10','02','12') {
    $script = (Get-ChildItem "sql/${number}_*.sql").FullName
    psql -h localhost -U postgres -d library_project -X -v ON_ERROR_STOP=1 -f $script
    if ($LASTEXITCODE -ne 0) { throw "Не выполнен $script" }
}
```

Модули 08–10 создают бизнес-логику до заполнения. Seed выдаёт и возвращает часть книг через те же объекты БД. Файлу 12 нужны права CREATEROLE. Файлы 03–07 и 13 запускаются после заполнения. Файл 11 запускайте в отдельной копии: он сохраняет демонстрационную выдачу и намеренно вызывает ошибку для проверки отката.

### Восстановление из backup

Создайте пустую базу и выполните из корня:

```powershell
createdb -h localhost -U postgres library_project
pg_restore -h localhost -U postgres --exit-on-error -d library_project submission/library_project.backup
psql -h localhost -U postgres -d library_project -X -v ON_ERROR_STOP=1 -f sql/12_permissions.sql
```

Последняя команда восстанавливает учебные права и глобальную роль `catalog_reader`. В backup сохранена исходная база с 12 выдачами.

### Запуск GUI

```powershell
.\.venv\Scripts\python.exe -m streamlit run app/main.py
```

| Роль | Логин | Учебный пароль |
|---|---|---|
| Библиотекарь | admin | Admin123! |
| Читатель | reader01 | Customer123! |
| Второй читатель | reader02 | Customer123! |

Пароли читателей `reader03`–`reader11` такие же. Это демонстрационные аккаунты. База хранит PBKDF2-HMAC-SHA256 с индивидуальными солями и 600 000 итераций. Роли `admin` и `reader` относятся к приложению, а `catalog_reader` относится к PostgreSQL.

## Демонстрация на защите

1. Откройте браузер в двух отдельных сессиях. В одной войдите как библиотекарь и откройте Dashboard, в другой войдите как читатель.
2. Найдите книгу по названию или автору, проверьте фильтр жанра и добавьте книгу в список. Укажите количество и подтвердите выдачу. Срок возврата по умолчанию 14 дней.
3. Проверьте «Мои выдачи» и новый номер. У библиотекаря нажмите «Обновить» в Dashboard. Новый номер появится в разделе «Выдачи», а счётчики Dashboard вырастут при включённой в период дате выдачи.
4. Отметьте возврат. Статус изменится, доступные экземпляры вернутся в фонд. Просрочку можно отметить после истечения срока. Период Dashboard фильтрует по дате выдачи в часовом поясе Казахстана и учитывает в исторических объёмах выданные экземпляры, включая возвращённые.

[Критерии](docs/criteria_checklist.md) · [ER-диаграмма](docs/erd.md) · [Нормализация](docs/normalization.md) · [30 запросов](docs/queries.md) · [Аналитические отчёты](docs/reports.md) · [Проверка](docs/verification.md)
