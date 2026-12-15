import psycopg
import streamlit as st

from admin import admin_panel
from auth import login
from layout import load_styles
from reader import reader_panel

st.set_page_config(page_title="EAAA — Библиотека", layout="wide")
load_styles()

try:
    user = st.session_state.get("user")
    if user is None:
        login()
    else:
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
