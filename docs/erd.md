# ER-диаграмма

![Семь таблиц библиотеки](erd.png)

```mermaid
erDiagram
    USERS ||--o{ LOANS : borrows
    USERS ||--o| READING_LISTS : prepares
    GENRES ||--o{ BOOKS : classifies
    LOANS ||--o{ LOAN_ITEMS : includes
    BOOKS ||--o{ LOAN_ITEMS : appears
    READING_LISTS ||--o{ READING_LIST_ITEMS : includes
    BOOKS ||--o{ READING_LIST_ITEMS : appears
    USERS {
        integer id PK
        text username UK
        text password_hash
        text full_name
        text email UK
        text role
    }
    GENRES {
        integer id PK
        text name UK
    }
    BOOKS {
        integer id PK
        integer genre_id FK
        text name
        text author
        integer publication_year
        integer available
    }
    LOANS {
        integer id PK
        integer user_id FK
        timestamptz created_at
        date due_on
        text status
    }
    LOAN_ITEMS {
        integer loan_id PK,FK
        integer book_id PK,FK
        integer quantity
    }
    READING_LISTS {
        integer id PK
        integer user_id UK,FK
    }
    READING_LIST_ITEMS {
        integer list_id PK,FK
        integer book_id PK,FK
        integer quantity
    }
```

PostgreSQL допускает временно пустую выдачу внутри транзакции. Приложение фиксирует выдачу только с позициями.
