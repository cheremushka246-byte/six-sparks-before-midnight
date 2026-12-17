import streamlit as st

from game.state import initialize_state


st.set_page_config(
    page_title="Шесть искр до полуночи",
    page_icon="🎄",
    layout="wide",
)

initialize_state()

st.title("🎄 Шесть искр до полуночи")
st.info("Каркас проекта готов. Игровые сцены будут добавляться поэтапно.")
