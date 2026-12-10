import hashlib
import hmac

import streamlit as st

from database import connect


def password_matches(password, stored):
    salt, expected = stored.split("$")
    digest = hashlib.pbkdf2_hmac("sha256", password.encode(), bytes.fromhex(salt), 600_000)
    return hmac.compare_digest(digest.hex(), expected)


def login():
    st.header("Вход")
    with st.form("login"):
        username = st.text_input("Логин", max_chars=60)
        password = st.text_input("Пароль", type="password", max_chars=128)
        if not st.form_submit_button("Войти"):
            return
    with connect() as conn:
        user = conn.execute(
            "SELECT id, role, password_hash FROM users WHERE username = %s",
            (username.strip().lower(),),
        ).fetchone()
    if user and password_matches(password, user["password_hash"]):
        st.session_state.user = {"id": user["id"], "role": user["role"]}
        st.session_state.pop("notice", None)
        st.rerun()
    st.error("Неверный логин или пароль.")


def require_role(role):
    user = st.session_state.get("user")
    if user is None or user["role"] != role:
        st.error("Недостаточно прав.")
        st.stop()
    return user["id"]
