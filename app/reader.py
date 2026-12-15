import re

import streamlit as st

from auth import require_role
from database import connect
from layout import navigation


def reader_panel():
    user_id = require_role("reader")
    section = navigation(["Каталог", "Список выдачи", "Мои выдачи", "Профиль"])
    if section != "Каталог":
        st.title(section)
    with connect() as conn:
        if section == "Каталог":
            message = catalog(conn, user_id)
        elif section == "Список выдачи":
            message = reading_list(conn, user_id)
        elif section == "Мои выдачи":
            message = loans(conn, user_id)
        else:
            message = profile(conn, user_id)
    if message:
        st.session_state.notice = message
        st.rerun()


def lock_reading_list(conn, user_id):
    conn.execute("INSERT INTO reading_lists (user_id) VALUES (%s) ON CONFLICT (user_id) DO NOTHING", (user_id,))
    return conn.execute("SELECT id FROM reading_lists WHERE user_id=%s FOR UPDATE", (user_id,)).fetchone()["id"]


def catalog(conn, user_id):
    names = {r["id"]: r["name"] for r in conn.execute("SELECT * FROM genres ORDER BY name")}
    st.html("""<div class="library-hero">
      <h1>Найдите книгу</h1>
      <p>Ищите по названию или автору. Уточняйте результаты по жанру и наличию.</p>
    </div>""")
    with st.container(key="catalog_filters"):
        left, right = st.columns([3, 2])
        search = left.text_input("Поиск по названию или автору", placeholder="Например, Dune или Camus", max_chars=100)
        genre = right.selectbox("Жанр", [0, *names], format_func=lambda i: names.get(i, "Все жанры"))
        available = st.checkbox("Только в наличии")
    rows = conn.execute("""
        SELECT p.id, p.name, p.author, c.name AS genre, p.publication_year, p.available
        FROM books p JOIN genres c ON c.id=p.genre_id
        WHERE (p.name ILIKE %s OR p.author ILIKE %s) AND (%s = 0 OR p.genre_id = %s) AND (NOT %s OR p.available > 0)
        ORDER BY p.name
    """, (f"%{search.strip()}%", f"%{search.strip()}%", genre, genre, available)).fetchall()
    if not rows:
        st.info("По выбранным условиям книг нет.")
        return
    st.subheader("Каталог")
    st.caption(f"Найдено книг: {len(rows)}")
    detail, results = st.columns([2, 3])
    by_id = {r["id"]: r for r in rows}
    with results:
        for row in rows:
            with st.container(border=True):
                st.button(row["name"], key=f"open_book_{row['id']}", use_container_width=True,
                          on_click=lambda book_id=row["id"]: st.session_state.update(catalog_book=book_id))
                st.caption(f"{row['author']} · {row['publication_year']} · {row['genre']}")
    book_id = st.session_state.get("catalog_book")
    if book_id not in by_id:
        book_id = rows[0]["id"]
    item = by_id[book_id]
    with detail.container(border=True):
        st.subheader(item["name"])
        st.write(item["author"])
        st.caption(f'{item["genre"]} · {item["publication_year"]} г.')
        st.write(f'Доступно: {item["available"]} экз.')
        if not item["available"]:
            return
        with st.form(f"add_{book_id}", border=False):
            quantity = st.number_input("Количество", 1, item["available"], 1)
            if not st.form_submit_button("Добавить в список", type="primary"):
                return
        list_id = lock_reading_list(conn, user_id)
        current = conn.execute("""
            SELECT quantity FROM reading_list_items WHERE list_id=%s AND book_id=%s
        """, (list_id, book_id)).fetchone()
        if quantity + (current["quantity"] if current else 0) > item["available"]:
            st.warning("Суммарное количество в списке превышает доступное число экземпляров.")
            return
        conn.execute("""
            INSERT INTO reading_list_items (list_id,book_id,quantity) VALUES (%s,%s,%s)
            ON CONFLICT (list_id,book_id) DO UPDATE SET quantity=reading_list_items.quantity+excluded.quantity
        """, (list_id, book_id, quantity))
        return "Книга добавлена в список."


def reading_list(conn, user_id):
    rows = conn.execute("""
        SELECT p.id, p.name, p.publication_year, p.available, i.quantity
        FROM reading_lists c JOIN reading_list_items i ON i.list_id=c.id JOIN books p ON p.id=i.book_id
        WHERE c.user_id=%s ORDER BY p.id
    """, (user_id,)).fetchall()
    if not rows:
        st.info("Список выдачи пуст.")
        return
    st.dataframe(rows, hide_index=True)
    total = sum(row["quantity"] for row in rows)
    st.write(f"Экземпляров к выдаче: {total}")
    by_id = {r["id"]: r for r in rows}
    book_id = st.selectbox("Изменить позицию", list(by_id), format_func=lambda i: by_id[i]["name"])
    item = by_id[book_id]
    with st.form(f"cart_item_{book_id}"):
        quantity = st.number_input("Новое количество (0 удаляет позицию)", 0,
                                   max(item["available"], item["quantity"]), item["quantity"])
        if st.form_submit_button("Обновить список"):
            list_id = lock_reading_list(conn, user_id)
            if quantity > item["available"]:
                st.warning("Введите количество в пределах остатка.")
                return
            if quantity:
                conn.execute("UPDATE reading_list_items SET quantity=%s WHERE list_id=%s AND book_id=%s",
                             (quantity, list_id, book_id))
            else:
                conn.execute("DELETE FROM reading_list_items WHERE list_id=%s AND book_id=%s", (list_id, book_id))
            return "Список выдачи обновлён."
    confirmed = st.checkbox("Подтверждаю выдачу")
    if st.button("Оформить выдачу", type="primary", disabled=not confirmed):
        list_id = lock_reading_list(conn, user_id)
        current = conn.execute("""
            SELECT p.id,p.name,p.publication_year,p.available,i.quantity FROM reading_list_items i
            JOIN books p ON p.id=i.book_id WHERE i.list_id=%s ORDER BY p.id
            FOR UPDATE OF p
        """, (list_id,)).fetchall()
        if current != rows:
            st.session_state.notice = "Список или доступность книг изменились. Проверьте позиции перед выдачей."
            st.rerun()
        if any(row["quantity"] > row["available"] for row in current):
            st.warning("Некоторых экземпляров не хватает. Обновите количество.")
            return
        loan_id = conn.execute("INSERT INTO loans (user_id) VALUES (%s) RETURNING id", (user_id,)).fetchone()["id"]
        conn.execute("""
            INSERT INTO loan_items (loan_id,book_id,quantity)
            SELECT %s,i.book_id,i.quantity FROM reading_list_items i
            WHERE i.list_id=%s ORDER BY i.book_id
        """, (loan_id, list_id))
        conn.execute("DELETE FROM reading_list_items WHERE list_id=%s", (list_id,))
        return f"Выдача №{loan_id} оформлена."


def loans(conn, user_id):
    rows = conn.execute("""
        SELECT id, created_at, due_on, status, loan_copies(id) AS copies FROM loans
        WHERE user_id=%s ORDER BY id DESC
    """, (user_id,)).fetchall()
    if not rows:
        st.info("У вас пока нет выдач.")
        return
    st.dataframe(rows, hide_index=True)
    selected = st.selectbox("Выдача", [r["id"] for r in rows])
    items = conn.execute("""
        SELECT p.name, p.author, i.quantity FROM loan_items i
        JOIN books p ON p.id=i.book_id JOIN loans o ON o.id=i.loan_id
        WHERE o.id=%s AND o.user_id=%s ORDER BY p.id
    """, (selected, user_id)).fetchall()
    st.dataframe(items, hide_index=True)


def profile(conn, user_id):
    user = conn.execute("SELECT username,full_name,email FROM users WHERE id=%s", (user_id,)).fetchone()
    st.write(user["username"])
    with st.form("profile"):
        name = st.text_input("Имя", user["full_name"], max_chars=100)
        email = st.text_input("Email", user["email"] or "", max_chars=254)
        if st.form_submit_button("Сохранить профиль"):
            if not name.strip() or (email.strip() and not re.fullmatch(r"[^\s@]+@[^\s@]+\.[^\s@]+", email.strip())):
                st.warning("Введите имя и корректный email либо оставьте email пустым.")
                return
            conn.execute("UPDATE users SET full_name=%s,email=%s WHERE id=%s",
                         (name.strip(), email.strip().lower() or None, user_id))
            return "Профиль сохранён."
