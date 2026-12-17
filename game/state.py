import streamlit as st


def initialize_state() -> None:
    """Initialize only persistent state shared across game scenes."""
    defaults = {
        "screen": "main_menu",
        "active_character": "Артём",
        "talked_to": [],
        "earned_sparks": [],
        "player_x": 7,
        "player_y": 11,
    }

    for key, value in defaults.items():
        if key not in st.session_state:
            st.session_state[key] = value
