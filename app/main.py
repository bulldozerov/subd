import psycopg
import streamlit as st

from admin import admin_panel
from auth import login
from reader import reader_panel

st.set_page_config(page_title="Library Management System", layout="wide")
st.title("Library Management System")

try:
    user = st.session_state.get("user")
    if user is None:
        login()
    else:
        st.sidebar.caption("Библиотекарь" if user["role"] == "admin" else "Читатель")
        if st.sidebar.button("Выйти"):
            st.session_state.clear()
            st.rerun()
        if notice := st.session_state.pop("notice", None):
            st.success(notice)
        if user["role"] == "admin":
            admin_panel()
        else:
            reader_panel()
except psycopg.OperationalError:
    st.error("PostgreSQL недоступен. Проверьте подключение и повторите операцию.")
except psycopg.errors.UniqueViolation:
    st.error("Такая запись уже существует.")
except psycopg.errors.ForeignKeyViolation:
    st.error("Запись связана с другими данными. Удаление или изменение невозможно.")
except psycopg.errors.RaiseException as error:
    if error.diag.message_primary.startswith("Insufficient copies"):
        st.error("Доступных экземпляров не хватает. Проверьте список выдачи.")
    elif error.diag.message_primary == "Loan deadline has not passed":
        st.error("Срок возврата ещё не истёк.")
    else:
        st.error("Выдача отсутствует или книги уже возвращены.")
except psycopg.Error:
    st.error("Операция не выполнена. Проверьте введённые данные.")
