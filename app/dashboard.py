from datetime import datetime, timedelta
from zoneinfo import ZoneInfo

import pandas as pd
import plotly.express as px
import streamlit as st

from auth import require_role
from database import connect

PERIOD = "created_at >= %s::date AND created_at < (%s::date + 1)"
KPI_SQL = f"""
    WITH issues AS (
        SELECT user_id, loan_copies(id) AS copies FROM loans WHERE {PERIOD}
    )
    SELECT coalesce(sum(copies),0) AS copies, count(*) AS loans,
           count(DISTINCT user_id) AS readers, coalesce(avg(copies),0) AS average
    FROM issues
"""
DAILY_SQL = f"""
    SELECT created_at::date AS day, sum(loan_copies(id)) AS copies
    FROM loans WHERE {PERIOD} GROUP BY day ORDER BY day
"""
GENRE_SQL = f"""
    SELECT g.name AS genre, sum(i.quantity) AS copies
    FROM loans l JOIN loan_items i ON i.loan_id=l.id
    JOIN books b ON b.id=i.book_id JOIN genres g ON g.id=b.genre_id
    WHERE {PERIOD} GROUP BY g.name ORDER BY copies DESC, genre
"""
STATUS_SQL = f"""
    SELECT status, count(*) AS loans FROM loans WHERE {PERIOD} GROUP BY status ORDER BY status
"""
BOOK_SQL = f"""
    SELECT b.name AS book, b.author, sum(i.quantity) AS copies, count(*) AS loans
    FROM loans l JOIN loan_items i ON i.loan_id=l.id JOIN books b ON b.id=i.book_id
    WHERE {PERIOD} GROUP BY b.id ORDER BY copies DESC, loans DESC, b.id LIMIT 10
"""


def dashboard():
    require_role("admin")
    today = datetime.now(ZoneInfo("Asia/Almaty")).date()
    with st.container(key="catalog_filters"):
        dates, action = st.columns([3, 1], vertical_alignment="bottom")
        period = dates.date_input("Период", (today - timedelta(days=59), today))
        action.button("Обновить", type="primary", help="Повторно получить данные из PostgreSQL")
    if len(period) != 2:
        st.info("Выберите начало и конец периода.")
        return

    with connect() as conn:
        conn.execute("SET TRANSACTION ISOLATION LEVEL REPEATABLE READ READ ONLY")
        kpi = conn.execute(KPI_SQL, period).fetchone()
        daily = conn.execute(DAILY_SQL, period).fetchall()
        genres = conn.execute(GENRE_SQL, period).fetchall()
        statuses = conn.execute(STATUS_SQL, period).fetchall()
        books = conn.execute(BOOK_SQL, period).fetchall()

    labels = ["Выдано экземпляров", "Выдачи", "Читатели", "Экз. на выдачу"]
    values = [kpi["copies"], kpi["loans"], kpi["readers"], f'{kpi["average"]:.2f}']
    for column, label, value in zip(st.columns(4), labels, values):
        column.metric(label, value)
    if not kpi["loans"]:
        st.info("За выбранный период выдач нет.")
        return
    st.plotly_chart(px.line(pd.DataFrame(daily), x="day", y="copies", markers=True,
                            color_discrete_sequence=["#007993"], height=330,
                            title="Выданные экземпляры по датам",
                            labels={"day": "Дата выдачи", "copies": "Экземпляры"}))
    genre_chart, status_chart = st.columns(2)
    if genres:
        genre_chart.plotly_chart(px.bar(pd.DataFrame(genres), x="genre", y="copies", title="Выдачи по жанрам",
                               color_discrete_sequence=["#007993"], height=330,
                               labels={"genre": "Жанр", "copies": "Экземпляры"}))
    status_names = {"issued": "Выдана", "overdue": "Просрочена", "returned": "Возвращена"}
    for row in statuses:
        row["status"] = status_names[row["status"]]
    status_chart.plotly_chart(px.pie(pd.DataFrame(statuses), names="status", values="loans",
                                    color_discrete_sequence=["#007993", "#b84122", "#486e83"],
                                    hole=0.52, height=330, title="Статусы выдач"))
    st.subheader("Популярные книги")
    if books:
        st.dataframe(books, hide_index=True, column_config={
            "book": "Книга", "author": "Автор", "copies": "Экземпляры", "loans": "Выдачи"
        })
    else:
        st.info("За выбранный период нет выданных экземпляров.")
