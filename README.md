# Шесть искр до полуночи

Новогоднее RPG-приключение для Streamlit про Артема, Аню, Таню, Ферузу, Алину и Лилю.

## Локальный запуск

```bash
python -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
python -m streamlit run app.py
```

## Структура

- `app.py` - точка входа Streamlit
- `game/` - состояние, сцены, персонажи и пиксельная графика
- `assets/` - изображения, шрифты и звуки
- `.streamlit/` - настройки приложения