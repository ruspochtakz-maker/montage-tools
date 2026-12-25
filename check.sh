#!/usr/bin/env bash
# Короткая проверка каждой программы, около минуты.
M="${MONTAGE_HOME:-/opt/montage}"
K="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
W="$M/whisper.cpp"
BROWSER=()
[ -x /opt/pw-browsers/chromium_headless_shell ] && BROWSER=(--browser-executable=/opt/pw-browsers/chromium_headless_shell)

t_ffmpeg() { ffmpeg -nostdin -v error -y -f lavfi -i testsrc=d=2 "$T/a.mp4" && ffmpeg -nostdin -v error -y -ss 1 -i "$T/a.mp4" "$T/b.mp4" && [ -s "$T/b.mp4" ]; }
t_whisper() { ffmpeg -nostdin -v error -y -i "$W/samples/jfk.wav" -ar 16000 "$T/j.wav" && "$W/build/bin/whisper-cli" -m "$W/models/ggml-small.bin" -f "$T/j.wav" -osrt -of "$T/j" && grep -qi country "$T/j.srt"; }
t_remotion() { cd "$M/remotion" && npx remotion render src/index.jsx Test "$T/r.mp4" --concurrency=1 "${BROWSER[@]}" && [ -s "$T/r.mp4" ]; }
t_hyperframes() {
  mkdir "$T/hf" && cat > "$T/hf/index.html" <<'H'
<!doctype html><html><body><div id="root" data-composition-id="main" data-start="0" data-duration="1" data-width="640" data-height="360"><div id="t" class="clip" data-start="0" data-duration="1" data-track-index="0">OK</div></div></body></html>
H
  hyperframes render "$T/hf" -o "$T/h.mp4" && [ -s "$T/h.mp4" ]; }
t_ytdlp() { yt-dlp -o "$T/y.%(ext)s" https://raw.githubusercontent.com/ggml-org/whisper.cpp/master/samples/jfk.wav && [ -s "$T/y.wav" ]; }
t_librosa() { "$M/py/bin/python" -c "import librosa, whisper"; }
t_manim() { "$M/manim/bin/manim" --version; }
t_blender5() { "$M/blender5/blender5" --version | grep -q 'Blender 5'; }
t_skills() { local x bad=0; for x in "$K"/*; do [ -L "$x" ] && [ ! -f "$x/SKILL.md" ] && { echo "сломан: $x"; bad=1; }; done; [ -f "$K/odysseus/SKILL.md" ] && [ -f "$K/graph/SKILL.md" ] && [ $bad = 0 ]; }

P=()
for t in ffmpeg whisper remotion hyperframes ytdlp librosa manim blender5 skills; do
  ( if "t_$t" >"$T/$t.log" 2>&1; then echo "✓ $t"; else echo "✗ $t"; tail -5 "$T/$t.log"; exit 1; fi ) & P+=($!)
done
bad=0; for p in "${P[@]}"; do wait "$p" || bad=1; done
exit $bad
