# montage-tools

Набор для видеомонтажа. Пользователь пишет по-русски, отвечай по-русски.

- Если `/opt/montage` нет, а задача про монтаж, запусти `bash install.sh` (1–5 минут), затем `bash check.sh`.
- Программы лежат в `/opt/montage`: `remotion/`, `whisper.cpp/build/bin/whisper-cli` (модель `models/ggml-small.bin`), `py/` (librosa, whisper), `manim/`, `blender5/`.
- Для Cinematic City задавай `BLENDER=blender5 PYTHON=/opt/montage/py/bin/python`.
- Движок zach-d-films и другие WebGL-скиллы без видеокарты запускай с `GL=swiftshader`.
- Репозиторий публичный: не добавляй сюда ключи, личные данные и исходные видео.
- Новый скилл сначала проверь, потом впиши в `skills.txt` с полным коммитом.
