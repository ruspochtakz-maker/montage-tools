# montage-tools

Набор для видеомонтажа в Claude Code: программы и скиллы ставятся одной командой, в проверенных версиях.

```bash
bash install.sh
```

```bash
bash check.sh
```

Нужны Linux (Ubuntu/Debian), Node.js 20+, [uv](https://docs.astral.sh/uv/) и около 9 ГБ места. После установки начните новую сессию или наберите `/`, чтобы увидеть скиллы.

## Что ставится

- **Программы:** Remotion, HyperFrames, FFmpeg, whisper.cpp (многоязычная модель small), yt-dlp, Manim, librosa, Rapier, OpenAI Whisper, Blender 5.3 (команда `blender5`).
- **Скиллы:** список и точные коммиты в [`skills.txt`](skills.txt). Чужой код здесь не хранится: скрипт скачивает его у авторов, у каждого своя лицензия.

## Что важно знать

- Хуки Odysseus и Watch намеренно не подключаются.
- Для video-use нужен ключ ElevenLabs. Не кладите ключи в этот репозиторий: он публичный.
- Blender MCP не ставится: он работает только с Blender, открытым на вашем компьютере.
- Для YouTube в облачной среде Claude нужно разрешить `www.youtube.com` и `*.googlevideo.com`.
- Remotion бесплатен для частных лиц и небольших команд, крупным компаниям нужна [лицензия](https://www.remotion.dev/license).
- Для Cinematic City указывайте `BLENDER=blender5`: Blender 4 ему не подходит.
