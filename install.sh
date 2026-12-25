#!/usr/bin/env bash
# Ставит программы для монтажа и проверенные версии скиллов (Linux, Ubuntu/Debian).
# Можно запускать повторно: готовое пропускается.
#   bash install.sh
# MONTAGE_HOME      куда ставить программы (по умолчанию /opt/montage)
# CLAUDE_SKILLS_DIR куда подключать скиллы (по умолчанию ~/.claude/skills)
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
M="${MONTAGE_HOME:-/opt/montage}"
K="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}"
LOG="$M/logs"
mkdir -p "$M/repos" "$K" "$LOG"
export PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD=1

step() { # step <имя> <функция>: шаги идут параллельно, у каждого свой журнал
  ( if "$2" >"$LOG/$1.log" 2>&1; then echo "✓ $1"; else echo "✗ $1: журнал $LOG/$1.log"; exit 1; fi ) &
  PIDS+=($!)
}

system_packages() {
  local need=()
  command -v ffmpeg >/dev/null || need+=(ffmpeg)
  command -v cmake >/dev/null || need+=(cmake)
  command -v g++ >/dev/null || need+=(g++)
  command -v blender >/dev/null || need+=(blender)
  pkg-config --exists pangocairo 2>/dev/null || need+=(libpango1.0-dev libcairo2-dev pkg-config python3-dev)
  [ ${#need[@]} -eq 0 ] && return 0
  local sudo=""; [ "$(id -u)" = 0 ] || sudo=sudo
  $sudo apt-get update -qq || true   # недоступный сторонний репозиторий не должен мешать
  $sudo env DEBIAN_FRONTEND=noninteractive apt-get install -y -qq "${need[@]}"
}

venv() { [ -x "$M/$1/bin/python" ] || uv venv -q --python 3.13 "$M/$1"; }

whisper_cpp() {
  local d="$M/whisper.cpp" rev=c331e9ca30b539cb5104150cabd654b6d6cd011c
  checkout ggml-org/whisper.cpp $rev . "$d"
  if [ ! -x "$d/build/bin/whisper-cli" ]; then
    cmake -S "$d" -B "$d/build" -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=OFF
    cmake --build "$d/build" -j"$(nproc)" --target whisper-cli
  fi
  if [ ! -s "$d/models/ggml-small.bin" ]; then
    curl -fL --retry 3 -sS -o "$d/models/ggml-small.bin.part" \
      https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-small.bin
    mv "$d/models/ggml-small.bin.part" "$d/models/ggml-small.bin"
  fi
}

remotion() {
  mkdir -p "$M/remotion/src"
  cp "$HERE/remotion/package.json" "$HERE/remotion/package-lock.json" "$M/remotion/"
  [ -e "$M/remotion/src/index.jsx" ] || cp "$HERE/remotion/src/index.jsx" "$M/remotion/src/"
  (cd "$M/remotion" && npm ci --no-fund --no-audit)
}

cli_tools() {
  command -v hyperframes >/dev/null || npm i -g --no-fund --no-audit hyperframes@0.10.70
  command -v yt-dlp >/dev/null || uv tool install yt-dlp
  [ -e /etc/yt-dlp.conf ] || cp "$HERE/config/yt-dlp.conf" /etc/yt-dlp.conf || echo "нет прав на /etc/yt-dlp.conf, пропускаю"
}

python_tools() {
  venv py
  uv pip install -q --python "$M/py/bin/python" librosa==1.1.0 openai-whisper==20250625 "Pillow>=10.2" requests matplotlib numpy
}

manim_tool() { venv manim; uv pip install -q --python "$M/manim/bin/python" manim==0.22.1; }

blender5() { # Blender 5.3 как модуль Python: нужен скиллу Cinematic City
  venv blender5
  uv pip install -q --python "$M/blender5/bin/python" bpy==5.3.1 pillow
  cp "$HERE/blender5/run.py" "$M/blender5/run.py"
  printf '#!/bin/sh\nexec "%s/blender5/bin/python" "%s/blender5/run.py" "$@"\n' "$M" "$M" > "$M/blender5/blender5"
  chmod +x "$M/blender5/blender5"
  [ -e /usr/local/bin/blender5 ] || ln -s "$M/blender5/blender5" /usr/local/bin/blender5 || echo "запускайте $M/blender5/blender5"
}

checkout() { # checkout <репозиторий> <коммит> <папка> <куда>
  [ -d "$4/.git" ] || git init -q "$4"
  [ "$(git -C "$4" rev-parse -q --verify HEAD 2>/dev/null)" = "$2" ] && return 0
  git -C "$4" remote get-url origin >/dev/null 2>&1 || git -C "$4" remote add origin "https://github.com/$1"
  [ "$3" = . ] || git -C "$4" sparse-checkout set "$3"
  GIT_LFS_SKIP_SMUDGE=1 git -C "$4" fetch -q --depth 1 --filter=blob:none origin "$2"
  GIT_LFS_SKIP_SMUDGE=1 git -C "$4" checkout -q "$2"
}

link() { # link <папка скилла> [имя]
  local n="${2:-$(basename "$1")}"
  [ -f "$1/SKILL.md" ] || { echo "нет SKILL.md: $1"; return 1; }
  if [ -e "$K/$n" ] || [ -L "$K/$n" ]; then echo "уже есть: $n"; else ln -s "$1" "$K/$n"; fi
}

skills() {
  local R="$M/repos" repo rev dir s
  while read -r repo rev dir; do
    case "$repo" in ''|'#'*) continue ;; esac
    checkout "$repo" "$rev" "$dir" "$R/${repo/\//__}"
  done < "$HERE/skills.txt"

  for s in "$R"/greensock__gsap-skills/skills/*/ "$R"/artemnovitckii__claude-animation-skills/skills/*/ \
           "$R"/remi-kailli__blender-procedural-animation-skill/skills/*/; do link "${s%/}"; done
  for s in "$R"/heygen-com__hyperframes/skills/*/; do [ ! -f "$s/SKILL.md" ] || link "${s%/}"; done
  link "$R/remotion-dev__skills/skills/remotion-license"
  link "$R/remotion-dev__skills/skills/remotion-elements"
  link "$R/patch-gg__pixelfx/skills/pixelfx"
  link "$R/bradautomates__claude-video/skills/watch"
  link "$R/systoai-design__astra-animation" astra-animation
  link "$R/CharlieDreemur__Anyone3D" anyone3d
  link "$R/browser-use__video-use" video-use
  # Только скилл: хуки Odysseus и Watch намеренно не подключаются
  link "$R/shihaanhussain__odysseus/plugin/skills/odysseus"
  [ -e "$K/cinematic-blender-shots" ] || CLAUDE_SKILLS_DIR="$K" bash "$R/Prithvi-Web__cinematic-city-blender/install.sh"

  # Lemo Opuscar ищет библиотеку в ~/lemo-opuscar
  local L="$R/lemomo-ai__lemo-opuscar"
  link "$L/plugin/skills/lemo-opuscar"
  [ -e "$HOME/lemo-opuscar" ] || ln -s "$L" "$HOME/lemo-opuscar"
  (cd "$L" && npm i --silent --no-audit --no-fund && git checkout -q -- package.json package-lock.json
   [ -x .venv/bin/python ] || uv venv -q --python 3.13 .venv
   uv pip install -q --python .venv/bin/python -r requirements.txt)

  # Общий набор Claude Animation Skills
  local kit="$R/artemnovitckii__claude-animation-skills/kit" pw t
  (cd "$kit" && npm i --silent --no-audit --no-fund
   # в облаке Claude браузер уже есть, и к нему подходит только своя версия Playwright
   if pw=$(NODE_PATH="$(npm root -g)" node -p "require('playwright/package.json').version" 2>/dev/null); then
     npm i --silent --no-audit --no-fund "playwright@$pw"
   fi)
  if [ ! -s "$kit/vendor/gsap.min.js" ]; then
    mkdir -p "$kit/vendor"; t=$(mktemp -d)
    (cd "$t" && npm pack --silent gsap@3.12.5 >/dev/null && tar xzf gsap-3.12.5.tgz)
    cp "$t/package/dist/gsap.min.js" "$kit/vendor/"
  fi
  (cd "$R/CharlieDreemur__Anyone3D" && npm i --silent --no-audit --no-fund)
}

command -v uv >/dev/null || { echo "Нужен uv: https://docs.astral.sh/uv/"; exit 1; }
command -v npm >/dev/null || { echo "Нужен Node.js 20 или новее"; exit 1; }

PIDS=()
step system-packages system_packages
wait "${PIDS[0]}" || exit 1
PIDS=()
step whisper.cpp whisper_cpp
step remotion remotion
step hyperframes+yt-dlp cli_tools
step librosa+whisper python_tools
step manim manim_tool
step blender5 blender5
step skills skills
bad=0
for p in "${PIDS[@]}"; do wait "$p" || bad=1; done
[ $bad = 0 ] && echo "Готово. Проверка: bash $HERE/check.sh" || { echo "Часть шагов не удалась, смотрите журналы выше."; exit 1; }
