#!/usr/bin/env bash
# 05-tts-narration.sh - يحوّل نص لتعليق صوتي (Piper للعربي، Kokoro للإنجليزي، espeak بديل).
set -euo pipefail

usage() {
  cat <<'EOF'
الاستخدام:
  05-tts-narration.sh -t <ملف نص أو نص> -o <ملف WAV> [خيارات]

خيارات:
      --engine  piper | kokoro | espeak   (افتراضي piper)
      --voice   اسم الصوت:
                piper  → مسار موديل .onnx (افتراضي ~/voices/ar_JO-kareem-medium.onnx)
                kokoro → af_heart | am_michael | bf_emma ...
                espeak → ar | en | en-us ...
      --download  ينزّل موديل Piper العربي لو مش موجود
      --norm      يظبط منسوب الصوت بعد التوليد (loudnorm -14 LUFS)
  -h, --help    المساعدة

أمثلة:
  05-tts-narration.sh -t script.md -o voice.wav --engine piper --download --norm
  05-tts-narration.sh -t script_en.md -o voice_en.wav --engine kokoro --voice af_heart
EOF
}

TEXT=""; OUT="voice.wav"; ENGINE="piper"; VOICE=""; DOWNLOAD=0; NORM=0
VOICES_DIR="${HOME}/voices"

while [ $# -gt 0 ]; do
  case "$1" in
    -t|--text)   TEXT="${2:-}"; shift 2 ;;
    -o|--output) OUT="${2:-}"; shift 2 ;;
    --engine)    ENGINE="${2:-}"; shift 2 ;;
    --voice)     VOICE="${2:-}"; shift 2 ;;
    --download)  DOWNLOAD=1; shift ;;
    --norm)      NORM=1; shift ;;
    -h|--help)   usage; exit 0 ;;
    *) echo "خيار غير معروف: $1" >&2; usage; exit 1 ;;
  esac
done

[ -n "$TEXT" ] || { usage; exit 1; }
command -v ffmpeg >/dev/null || { echo "ffmpeg مش متثبت" >&2; exit 1; }

# لو -t ملف، نقراه؛ لو نص، بنستخدمه زي ما هو
if [ -f "$TEXT" ]; then
  tmp=$(mktemp); cp "$TEXT" "$tmp"; SRC="$tmp"
  # شيل تنسيقات ماركداون الأساسية عشان الصوت يطلع نضيف
  sed -i -e 's/^#\+\s*//g' -e 's/\*\*//g' -e 's/`//g' -e 's/\[\([^]]*\)\]([^)]*)/\1/g' "$tmp"
else
  SRC=$(mktemp); printf '%s\n' "$TEXT" > "$SRC"
fi
trap 'rm -f "$SRC"' EXIT

mkdir -p "$(dirname "$OUT")"

case "$ENGINE" in
  piper)
    command -v piper >/dev/null || { echo "piper مش متثبت: pip install piper-tts" >&2; exit 1; }
    MODEL="${VOICE:-$VOICES_DIR/ar_JO-kareem-medium.onnx}"
    if [ ! -f "$MODEL" ]; then
      if [ "$DOWNLOAD" -eq 1 ]; then
        mkdir -p "$(dirname "$MODEL")"
        base=$(basename "$MODEL")
        echo "بينزّل موديل Piper: $base"
        curl -fL -o "$MODEL" "https://huggingface.co/rhasspy/piper-voices/resolve/main/ar/ar_JO/kareem/medium/$base" || {
          echo "فشل التنزيل. نزّل الموديل يدويًا من:" >&2
          echo "  https://rhasspy.github.io/piper-samples/" >&2
          exit 1
        }
        curl -fL -o "$MODEL.json" "https://huggingface.co/rhasspy/piper-voices/resolve/main/ar/ar_JO/kareem/medium/$base.json"
      else
        echo "الموديل مش موجود: $MODEL" >&2
        echo "شغّل بـ --download أو حدد مسار موديل موجود بـ --voice" >&2
        exit 1
      fi
    fi
    echo "بيولّد الصوت بـ Piper: $(basename "$MODEL")"
    piper --model "$MODEL" --output_file "$OUT" < "$SRC"
    ;;
  kokoro)
    PY="python3"
    [ -x "${HOME}/.venv/content/bin/python" ] && PY="${HOME}/.venv/content/bin/python"
    "$PY" -c "import kokoro" 2>/dev/null || { echo "kokoro مش متثبت: pip install kokoro soundfile" >&2; exit 1; }
    V="${VOICE:-af_heart}"
    echo "بيولّد الصوت بـ Kokoro: $V"
    "$PY" - "$SRC" "$OUT" "$V" <<'PY'
import sys, numpy as np, soundfile as sf
from kokoro import KPipeline
src, out, voice = sys.argv[1], sys.argv[2], sys.argv[3]
text = open(src, encoding="utf-8").read().strip()
pipe = KPipeline(lang_code=voice[0] if voice[0] in "ab" else "a")
chunks = [a for _, _, a in pipe(text, voice=voice)]
if not chunks:
    sys.exit("مفيش صوت اتولد")
audio = np.concatenate([np.asarray(c) for c in chunks])
sf.write(out, audio, 24000)
print("كتب:", out, len(audio)/24000, "ثانية")
PY
    ;;
  espeak)
    command -v espeak-ng >/dev/null || { echo "espeak-ng مش متثبت: sudo apt install espeak-ng" >&2; exit 1; }
    V="${VOICE:-ar}"
    echo "بيولّد الصوت بـ espeak-ng: $V"
    espeak-ng -v "$V" -s 150 -f "$SRC" -w "$OUT"
    ;;
  *)
    echo "محرك غير معروف: $ENGINE" >&2; usage; exit 1 ;;
esac

if [ "$NORM" -eq 1 ]; then
  normed="${OUT%.wav}_norm.wav"
  ffmpeg -y -hide_banner -loglevel error -i "$OUT" -af loudnorm=I=-14:TP=-1.5:LRA=11 -ar 48000 "$normed"
  mv "$normed" "$OUT"
  echo "اتظبط المنسوب (-14 LUFS)"
fi

dur=$(ffprobe -v error -show_entries format=duration -of default=nw=1:nk=1 "$OUT" 2>/dev/null || echo "?")
echo "تم: $OUT (${dur}s، $(du -h "$OUT" | cut -f1))"
