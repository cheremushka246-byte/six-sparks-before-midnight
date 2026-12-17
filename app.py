import streamlit as st
from streamlit.components.v1 import html

from game.data import CHARACTERS
from game.pixel_art import character_sprite
from game.state import initialize_state


st.set_page_config(
    page_title="Шесть искр до полуночи",
    page_icon="🎄",
    layout="wide",
)

initialize_state()

st.markdown(
    """
    <style>
    :root {
      --ink: #111827;
      --panel: #171d2d;
      --gold: #e8bd6a;
      --red: #b94a54;
    }
    .stApp {
      background:
        radial-gradient(circle at 50% -20%, #26344e 0, #171d2d 38%, #111827 72%);
    }
    .block-container {
      max-width: 1320px;
      padding-top: 1.2rem;
      padding-bottom: 2rem;
    }
    h1 {
      letter-spacing: -1px;
      font-family: Georgia, "Times New Roman", serif;
    }
    .pixel-frame {
      border: 3px solid #4b566d;
      border-radius: 10px;
      overflow: hidden;
      box-shadow:
        0 0 0 3px #1a2030,
        0 18px 45px rgba(0, 0, 0, .38);
      background: #101827;
      line-height: 0;
    }
    .pixel-frame svg {
      width: 100%;
      height: auto;
      image-rendering: pixelated;
      image-rendering: crisp-edges;
      display: block;
    }
    .dialogue-box {
      min-height: 118px;
      margin-top: 14px;
      border: 3px solid #69718a;
      border-radius: 8px;
      padding: 14px 18px;
      background:
        linear-gradient(90deg, rgba(255,255,255,.025) 1px, transparent 1px),
        linear-gradient(rgba(255,255,255,.025) 1px, transparent 1px),
        #171d2d;
      background-size: 8px 8px;
      box-shadow: 0 8px 20px rgba(0,0,0,.22);
      color: #f8f5e9;
      font-size: 18px;
      line-height: 1.35;
    }
    .speaker {
      display: block;
      margin-bottom: 6px;
      color: #edc777;
      font-weight: 800;
      font-family: monospace;
      text-transform: uppercase;
    }
    div.stButton > button {
      border-radius: 6px;
      border: 2px solid #59627a;
      background: #252d43;
      color: #f8f5e9;
      font-family: monospace;
      min-height: 48px;
    }
    div.stButton > button:hover {
      border-color: #e3bd72;
      background: #303950;
      color: #fff7dc;
    }
    .control-title {
      font-family: monospace;
      color: #edc777;
      margin: 6px 0 12px;
    }
    </style>
    """,
    unsafe_allow_html=True,
)


st.title("🎄 Шесть искр до полуночи")

NPC_POSITIONS = {
    "Аня": (11, 7),
    "Феруза": (3, 7),
    "Таня": (13, 4),
    "Лиля": (10, 3),
    "Алина": (5, 4),
}

GRID = 56


def grid_to_px(position):
    grid_x, grid_y = position
    return 16 + grid_x * GRID, 8 + grid_y * GRID


def move_player(dx, dy):
    x = max(1, min(15, st.session_state.player_x + dx))
    y = max(2, min(11, st.session_state.player_y + dy))
    st.session_state.player_x = x
    st.session_state.player_y = y
    st.session_state.speaker = ""
    st.session_state.dialogue = "Артём осматривает комнату."


def talk_to_nearest():
    if st.session_state.screen != "room":
        return

    px, py = st.session_state.player_x, st.session_state.player_y
    nearest = None
    distance = 999
    for name, position in NPC_POSITIONS.items():
        dx = abs(px - position[0])
        dy = abs(py - position[1])
        candidate = dx + dy
        if candidate < distance:
            nearest = name
            distance = candidate

    if nearest is not None and distance <= 3:
        st.session_state.speaker = nearest
        st.session_state.dialogue = CHARACTERS[nearest]["line"]
        talked = set(st.session_state.talked_to)
        talked.add(nearest)
        st.session_state.talked_to = sorted(talked)
    else:
        st.session_state.speaker = ""
        st.session_state.dialogue = "Рядом никого нет. Подойди ближе к другу."


if "speaker" not in st.session_state:
    st.session_state.speaker = ""
    st.session_state.dialogue = "Артём осматривает комнату Алины."


if st.session_state.screen == "main_menu":
    st.markdown(
        """
        <div class="dialogue-box">
          <span class="speaker">Артём</span>
          Ухты... я серьезно нашел в себе капельку энергии прийти сегодня,
          я давно не видел своих друзей, здорово что мы все собрались,
          настроение у меня конечно как обычно мрачное... подойду и спрошу у друзей как они.
        </div>
        """,
        unsafe_allow_html=True,
    )
    if st.button("Войти в комнату", type="primary"):
        st.session_state.screen = "room"
        st.rerun()

elif st.session_state.screen == "room":
    sprite_groups = []
    for name, position in NPC_POSITIONS.items():
        px, py = grid_to_px(position)
        sprite_groups.append(character_sprite(name, CHARACTERS[name], px, py, scale=2))

    player_px, player_py = grid_to_px(
        (st.session_state.player_x, st.session_state.player_y)
    )
    sprite_groups.append(
        character_sprite("Артём", CHARACTERS["Артём"], player_px, player_py, scale=2)
    )

    sprites = "".join(sprite_groups)
    talked = set(st.session_state.talked_to)

    scene = f'''
    <svg viewBox="0 0 960 620" xmlns="http://www.w3.org/2000/svg" shape-rendering="crispEdges">
      <defs>
        <pattern id="floor" width="32" height="32" patternUnits="userSpaceOnUse">
          <rect width="32" height="32" fill="#6B8056"/>
          <rect width="16" height="16" fill="#71895A"/>
          <rect x="16" y="16" width="16" height="16" fill="#71895A"/>
          <rect x="3" y="5" width="3" height="2" fill="#91A16F"/>
          <rect x="21" y="20" width="4" height="2" fill="#587047"/>
        </pattern>
        <pattern id="wallpaper" width="48" height="48" patternUnits="userSpaceOnUse">
          <rect width="48" height="48" fill="#4C6673"/>
          <rect x="4" y="5" width="2" height="28" fill="#6F8B95"/>
          <rect x="42" y="8" width="2" height="28" fill="#384F5D"/>
          <rect x="11" y="9" width="7" height="5" fill="#B48A62"/>
          <rect x="30" y="28" width="8" height="5" fill="#B48A62"/>
        </pattern>
      </defs>

      <rect width="960" height="620" fill="#2D3D4A"/>
      <rect width="960" height="190" fill="url(#wallpaper)"/>
      <rect y="190" width="960" height="430" fill="url(#floor)"/>
      <rect x="0" y="186" width="960" height="10" fill="#8B5D45"/>
      <rect x="0" y="196" width="960" height="5" fill="#5A3D32"/>

      <rect x="40" y="52" width="190" height="108" fill="#26384A" stroke="#121923" stroke-width="7"/>
      <rect x="53" y="65" width="164" height="82" fill="#79A1A5"/>
      <rect x="61" y="73" width="148" height="66" fill="#9BC1C2"/>
      <rect x="69" y="82" width="132" height="4" fill="#D9E0CB"/>
      <rect x="48" y="160" width="174" height="10" fill="#6E4735"/>
      <rect x="40" y="171" width="190" height="8" fill="#3C2C28"/>

      <rect x="650" y="0" width="310" height="190" fill="#293A46"/>
      <rect x="675" y="28" width="260" height="130" fill="#6D8490" stroke="#1C2932" stroke-width="8"/>
      <rect x="690" y="43" width="230" height="100" fill="#9CC0B7"/>
      <rect x="805" y="43" width="8" height="100" fill="#5D7778"/>
      <rect x="690" y="88" width="230" height="8" fill="#5D7778"/>

      <rect x="322" y="255" width="330" height="154" rx="5" fill="#9A643E" stroke="#54372B" stroke-width="10"/>
      <rect x="300" y="400" width="374" height="30" fill="#7B5035" stroke="#4E342B" stroke-width="8"/>
      <rect x="314" y="430" width="24" height="72" fill="#594034"/>
      <rect x="636" y="430" width="24" height="72" fill="#594034"/>
      <rect x="360" y="285" width="44" height="18" fill="#D8D1B5"/>
      <rect x="414" y="278" width="38" height="28" fill="#C77948"/>
      <rect x="462" y="290" width="42" height="16" fill="#D7BE74"/>
      <rect x="516" y="280" width="38" height="26" fill="#E9D6A8"/>
      <rect x="572" y="292" width="38" height="14" fill="#A54E48"/>
      <rect x="374" y="268" width="20" height="8" fill="#F1C872"/>
      <rect x="426" y="262" width="18" height="8" fill="#69A17A"/>
      <rect x="524" y="266" width="22" height="8" fill="#73A3B7"/>

      <g transform="translate(800 175)">
        <rect x="-10" y="210" width="130" height="16" fill="#4E382E"/>
        <rect x="0" y="40" width="110" height="170" fill="#31583A" stroke="#1B3324" stroke-width="8"/>
        <rect x="12" y="52" width="86" height="150" fill="#3E7048"/>
        <polygon points="55,0 15,70 95,70" fill="#4D9060"/>
        <polygon points="55,45 7,122 103,122" fill="#3D7A4D"/>
        <polygon points="55,85 0,168 110,168" fill="#2F6740"/>
        <rect x="50" y="168" width="12" height="52" fill="#6A4A34"/>
        <rect x="15" y="48" width="8" height="8" fill="#D85B63"/>
        <rect x="82" y="72" width="8" height="8" fill="#E6C86C"/>
        <rect x="45" y="104" width="8" height="8" fill="#77A8C8"/>
        <rect x="69" y="141" width="8" height="8" fill="#D85B63"/>
        <rect x="26" y="150" width="8" height="8" fill="#E6C86C"/>
        <rect x="52" y="22" width="7" height="7" fill="#F8E3A1"/>
      </g>

      <rect x="95" y="330" width="150" height="165" fill="#633E32" stroke="#3B2925" stroke-width="8"/>
      <rect x="112" y="348" width="116" height="130" fill="#80554A"/>
      <rect x="125" y="365" width="90" height="16" fill="#A77A66"/>
      <rect x="125" y="396" width="90" height="16" fill="#A77A66"/>
      <rect x="125" y="427" width="90" height="16" fill="#A77A66"/>

      <rect x="270" y="82" width="58" height="70" fill="#C7A45F" stroke="#765E38" stroke-width="6"/>
      <rect x="282" y="94" width="34" height="46" fill="#E3CF98"/>
      <rect x="260" y="152" width="78" height="14" fill="#765E38"/>

      <rect x="0" y="570" width="960" height="50" fill="#263A3B"/>
      <rect x="0" y="570" width="960" height="8" fill="#8C5C43"/>

      <g opacity=".9">
        {sprites}
      </g>

      <g fill="#F4DCA1" opacity=".7">
        <rect x="30" y="112" width="3" height="3"/><rect x="218" y="95" width="3" height="3"/>
        <rect x="283" y="213" width="3" height="3"/><rect x="902" y="215" width="3" height="3"/>
        <rect x="728" y="535" width="3" height="3"/><rect x="176" y="510" width="3" height="3"/>
      </g>
    </svg>
    '''

    left, right = st.columns([4, 1], gap="medium")
    with left:
        html(
            f"""
            <style>
              html, body {{
                margin: 0;
                background: transparent;
                overflow: hidden;
              }}
              .pixel-frame {{
                width: 100%;
                border: 3px solid #4b566d;
                border-radius: 10px;
                overflow: hidden;
                box-shadow: 0 0 0 3px #1a2030, 0 18px 45px rgba(0,0,0,.38);
                background: #101827;
                line-height: 0;
              }}
              .pixel-frame svg {{
                width: 100%;
                height: auto;
                display: block;
                image-rendering: pixelated;
                image-rendering: crisp-edges;
              }}
            </style>
            <div class="pixel-frame">{scene}</div>
            """,
            height=620,
            scrolling=False,
        )
        speaker = st.session_state.speaker
        if speaker:
            dialogue = (
                f'<span class="speaker">{speaker}</span>'
                f"{st.session_state.dialogue}"
            )
        else:
            dialogue = (
                '<span class="speaker">Артём · '
                f'{len(talked)} / 5 друзей</span>{st.session_state.dialogue}'
            )
        st.markdown(f'<div class="dialogue-box">{dialogue}</div>', unsafe_allow_html=True)

    with right:
        st.markdown('<div class="control-title">УПРАВЛЕНИЕ</div>', unsafe_allow_html=True)
        st.caption("WASD / стрелки · E")
        st.button("▲ Вверх", on_click=move_player, args=(0, -1), use_container_width=True)
        c1, c2 = st.columns(2)
        with c1:
            st.button("◀ Влево", on_click=move_player, args=(-1, 0), use_container_width=True)
        with c2:
            st.button("Вправо ▶", on_click=move_player, args=(1, 0), use_container_width=True)
        st.button("▼ Вниз", on_click=move_player, args=(0, 1), use_container_width=True)
        st.button("E — поговорить", on_click=talk_to_nearest, type="primary", use_container_width=True)

        html(
            """
            <script>
            (function () {
              const doc = window.top.document;
              if (doc.__sixSparksKeysInstalled) return;
              doc.__sixSparksKeysInstalled = true;
              doc.addEventListener("keydown", function (event) {
                if (event.repeat) return;
                const key = event.key.toLowerCase();
                const labelMap = {
                  w: "Вверх", arrowup: "Вверх",
                  s: "Вниз", arrowdown: "Вниз",
                  a: "Влево", arrowleft: "Влево",
                  d: "Вправо", arrowright: "Вправо",
                  e: "поговорить", enter: "поговорить"
                };
                const label = labelMap[key];
                if (!label) return;
                event.preventDefault();
                const button = Array.from(doc.querySelectorAll("button"))
                  .find((item) => item.innerText.includes(label));
                if (button) button.click();
              });
            })();
            </script>
            """,
            height=0,
        )

    if len(talked) == 5:
        st.success("Все друзья заговорили с Артёмом.")
        if st.button("Продолжить к Госпоже Дурман", type="primary", use_container_width=True):
            st.session_state.screen = "curse"
            st.rerun()

elif st.session_state.screen == "curse":
    st.markdown(
        """
        <div class="dialogue-box">
          <span class="speaker">Госпожа Дурман</span>
          Музыка обрывается. Свет гаснет. По комнате разлетаются тёмные искры,
          а холодный ветер закрывает двери и окна.
        </div>
        """,
        unsafe_allow_html=True,
    )
    if st.button("Начать разделение друзей", type="primary", use_container_width=True):
        st.session_state.screen = "artem"
        st.rerun()

elif st.session_state.screen == "artem":
    st.markdown(
        """
        <div class="dialogue-box">
          <span class="speaker">Артём · Город недосказанных вещей</span>
          Шестеро друзей разлетелись в разные миры зеленой вспышкой.
          Испытание Артёма поработает следующим эпизодом.
        </div>
        """,
        unsafe_allow_html=True,
    )
    if st.button("Вернуться в комнату", use_container_width=True):
        st.session_state.screen = "main_menu"
        st.rerun()
