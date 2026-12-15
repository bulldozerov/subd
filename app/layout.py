from pathlib import Path

import streamlit as st


def load_styles():
    css = Path(__file__).with_name("library.css").read_text(encoding="utf-8")
    st.html(f"<style>{css}</style>")


def masthead():
    st.html("""
    <div class="library-masthead">
      <span class="library-mark" aria-label="EAAA" role="img"><span>E</span><span>A</span><span>A</span><span>A</span></span>
      <strong>Библиотека</strong>
    </div>""")


def navigation(sections):
    section = st.session_state.get("section")
    if section not in sections:
        section = sections[0]
    with st.container(key="library_navigation"):
        *links, exit_col = st.columns(len(sections) + 1)
        for index, (column, label) in enumerate(zip(links, sections)):
            column.button(label, key=f"nav_{index}", type="primary" if label == section else "tertiary",
                          on_click=st.session_state.update, kwargs={"section": label})
        if exit_col.button("Выйти", type="tertiary"):
            st.session_state.clear()
            st.rerun()
    masthead()
    if notice := st.session_state.pop("notice", None):
        st.success(notice)
    return section
