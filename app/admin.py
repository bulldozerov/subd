import streamlit as st

from auth import require_role
from dashboard import dashboard
from database import connect
from layout import navigation


def admin_panel():
    require_role("admin")
    section = navigation(["Книги", "Жанры", "Выдачи", "Читатели", "Dashboard"])
    st.title(section)
    if section == "Dashboard":
        dashboard()
        return
    with connect() as conn:
        if section == "Книги":
            message = books(conn)
        elif section == "Жанры":
            message = genres(conn)
        elif section == "Выдачи":
            message = loans(conn)
        else:
            rows = conn.execute(
                "SELECT username, full_name, email FROM users WHERE role = 'reader' ORDER BY id"
            ).fetchall()
            st.dataframe(rows, hide_index=True) if rows else st.info("Читателей пока нет.")
            message = None
    if message:
        st.session_state.notice = message
        st.rerun()


def books(conn):
    require_role("admin")
    rows = conn.execute("""
        SELECT p.id, p.name, p.author, c.name AS genre, p.genre_id, p.publication_year, p.available
        FROM books p JOIN genres c ON c.id = p.genre_id ORDER BY p.id
    """).fetchall()
    genre_names = {r["id"]: r["name"] for r in conn.execute("SELECT * FROM genres ORDER BY name")}
    if rows:
        st.dataframe(rows, hide_index=True)
    else:
        st.info("Книг пока нет.")
    if not genre_names:
        st.info("Сначала добавьте жанр.")
        return
    by_id = {r["id"]: r for r in rows}
    selected = st.selectbox("Книга", [None, *by_id], format_func=lambda i: by_id[i]["name"] if i else "Новая книга")
    item = by_id.get(selected)
    genre_ids = list(genre_names)
    with st.form(f"product_{selected}"):
        name = st.text_input("Название", value=item["name"] if item else "", max_chars=100)
        genre = st.selectbox("Жанр", genre_ids, format_func=genre_names.get,
                                index=genre_ids.index(item["genre_id"]) if item else 0)
        author = st.text_input("Автор", value=item["author"] if item else "", max_chars=100)
        publication_year = st.number_input("Год издания", 1400, 2100, item["publication_year"] if item else 2000)
        available = st.number_input("Доступные экземпляры", 0, 1_000_000, item["available"] if item else 0)
        if st.form_submit_button("Сохранить книгу"):
            if not name.strip() or not author.strip():
                st.warning("Укажите название и автора.")
                return
            values = (name.strip(), author.strip(), genre, publication_year, available)
            if item:
                updated = conn.execute("""
                    UPDATE books SET name=%s, author=%s, genre_id=%s, publication_year=%s, available=%s
                    WHERE id=%s AND available=%s
                """, (*values, selected, item["available"]))
                if not updated.rowcount:
                    st.warning("Остаток изменился. Повторите редактирование.")
                    return
            else:
                conn.execute("INSERT INTO books (name, author, genre_id, publication_year, available) VALUES (%s,%s,%s,%s,%s)", values)
            return "Книга сохранена."
    if item and st.checkbox("Подтверждаю удаление книги", key=f"delete_product_{selected}"):
        if st.button("Удалить книгу"):
            conn.execute("DELETE FROM books WHERE id = %s", (selected,))
            return "Книга удалена."


def genres(conn):
    require_role("admin")
    by_id = {r["id"]: r["name"] for r in conn.execute("SELECT * FROM genres ORDER BY name")}
    selected = st.selectbox("Жанр", [None, *by_id], format_func=lambda i: by_id[i] if i else "Новый жанр")
    if not by_id:
        st.info("Жанров пока нет.")
    with st.form(f"category_{selected}"):
        name = st.text_input("Название", by_id.get(selected, ""), max_chars=100)
        if st.form_submit_button("Сохранить жанр"):
            if not name.strip():
                st.warning("Укажите название.")
                return
            if selected:
                conn.execute("UPDATE genres SET name = %s WHERE id = %s", (name.strip(), selected))
            else:
                conn.execute("INSERT INTO genres (name) VALUES (%s)", (name.strip(),))
            return "Жанр сохранён."
    if selected and st.checkbox("Подтверждаю удаление жанра", key=f"delete_category_{selected}"):
        if st.button("Удалить жанр"):
            conn.execute("DELETE FROM genres WHERE id = %s", (selected,))
            return "Жанр удалён."


def loans(conn):
    require_role("admin")
    rows = conn.execute("""
        SELECT o.id, u.username, o.created_at, o.due_on, o.status, loan_copies(o.id) AS copies
        FROM loans o JOIN users u ON u.id = o.user_id ORDER BY o.id DESC
    """).fetchall()
    if not rows:
        st.info("Выдач пока нет.")
        return
    st.dataframe(rows, hide_index=True)
    by_id = {r["id"]: r for r in rows}
    loan_id = st.selectbox("Выдача", list(by_id))
    if by_id[loan_id]["status"] == "returned":
        st.info("Экземпляры по этой выдаче уже возвращены.")
        return
    statuses = ["issued", "overdue", "returned"]
    labels = {"issued": "Выдана", "overdue": "Просрочена", "returned": "Возвращена"}
    with st.form(f"status_{loan_id}"):
        status = st.selectbox("Статус", statuses, index=statuses.index(by_id[loan_id]["status"]),
                              format_func=labels.get)
        if st.form_submit_button("Изменить статус"):
            conn.execute("CALL change_loan_status(%s, %s)", (loan_id, status))
            return "Статус обновлён."
