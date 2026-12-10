BEGIN;
CREATE SCHEMA library;
SET LOCAL search_path = library, public;
CREATE TABLE users (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    username text NOT NULL UNIQUE CHECK (username = lower(username)),
    password_hash text NOT NULL,
    full_name text NOT NULL CHECK (btrim(full_name) <> ''),
    email text UNIQUE,
    role text NOT NULL DEFAULT 'reader' CHECK (role IN ('admin', 'reader'))
);
CREATE TABLE genres (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name text NOT NULL UNIQUE CHECK (btrim(name) <> '')
);
CREATE TABLE books (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    genre_id integer NOT NULL REFERENCES genres,
    name text NOT NULL CHECK (btrim(name) <> ''),
    author text NOT NULL CHECK (btrim(author) <> ''),
    publication_year integer NOT NULL CHECK (publication_year BETWEEN 1400 AND 2100),
    UNIQUE (name, author, publication_year),
    available integer NOT NULL DEFAULT 0 CHECK (available >= 0)
);
CREATE TABLE loans (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id integer NOT NULL REFERENCES users,
    created_at timestamptz NOT NULL DEFAULT now(),
    due_on date NOT NULL DEFAULT (current_date + 14),
    status text NOT NULL DEFAULT 'issued'
);
ALTER TABLE loans ADD CONSTRAINT valid_status
    CHECK (status IN ('issued', 'overdue', 'returned'));
CREATE TABLE loan_items (
    loan_id integer REFERENCES loans,
    book_id integer REFERENCES books,
    quantity integer NOT NULL CHECK (quantity > 0),
    PRIMARY KEY (loan_id, book_id)
);
CREATE TABLE reading_lists (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id integer NOT NULL UNIQUE REFERENCES users
);
CREATE TABLE reading_list_items (
    list_id integer REFERENCES reading_lists ON DELETE CASCADE,
    book_id integer REFERENCES books ON DELETE CASCADE,
    quantity integer NOT NULL CHECK (quantity > 0),
    PRIMARY KEY (list_id, book_id)
);
COMMIT;
