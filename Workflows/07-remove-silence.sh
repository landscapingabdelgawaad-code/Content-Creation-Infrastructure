#!/usr/bin/env bash
# 07-remove-silence.sh - يشيل السكتات والوقت الميت من الفيديو أو الصوت.
set -euo pipefail

usage() {
  cat <<'EOF'
الاستخدام:
  07-remove-silence.sh -i <ملف> -o <ملف المخرج> [خيارات]

خيارات:
      --threshold     عتبة الصمت، افتراضي -35dB
      --min-silence   أقل مدة صمت تتشال بالثواني، افتراضي 0.6
      --audio-only    يشتغل على الصوت بس (لو auto-editor مش متثبت)
  -h, --help          المساعدة

مثال:
  07-remove-silence.sh -i raw.mp4 -o clean.mp4 --threshold -35dB --min-silence 0.6
EOF
}

INPUT=""; OUT=""; THRESH="-35dB"; MINSIL="0.6"; AUDIO_ONLY=0

while [ $# -gt 0 ]; do
  case "$1" in
    -i|--input)     INPUT="${2:-}"; shift 2 ;;
    -o|--output)    OUT="${2:-}"; shift 2 ;;
    --threshold)    THRESH="${2:-}"; shift 2 ;;
    --min-silence)  MINSIL="${2:-}"; shift 2 ;;
    --audio-only)   AUDIO_ONLY=1; shift ;;
    -h|--help)      usage; exit 0 ;;
    *) echo "خيار غير معروف: $1" >&2; usage; exit 1 ;;
  esac
done

[ -n "$INPUT" ] && [ -n "$OUT" ] || { usage; exit 1; }
[ -f "$INPUT" ] || { echo "الملف مش موجود: $INPUT" >&2; exit 1; }
command -v ffmpeg >/dev/null || { echo "ffmpeg مش متثبت" >&2; exit 1; }

PY="python3"
[ -x "${HOME}/.venv/content/bin/python" ] && PY="${HOME}/.venv/content/bin/python"

if [ "$AUDIO_ONLY" -eq 0 ] && "$PY" -c "import auto_editor" >/dev/null 2>&1; then
  echo "بيشتغل بـ auto-editor ..."
  "$PY" -m auto_editor "$INPUT" --output "$OUT" --margin 0.2sec
else
  echo "auto-editor مش متاح (أو طلبت --audio-only). هنشيل الصمت من الصوت بـ ffmpeg."
  secs="${MINSIL}"
  ffmpeg -y -hide_banner -loglevel error -i "$INPUT" \
    -af "silenceremove=stop_periods=-1:stop_duration=${secs}:stop_threshold=${THRESH}" \
    -c:v copy -c:a aac -b:a 192k "$OUT"
  echo "ملاحظة: في وضع الصوت بس، الفيديو بيتقص من الآخر مش من النص."
  echo "        لتقص دقيق للفيديو كله: pip install auto-editor"
fi

echo "تم: $OUT ($(du -h "$OUT" | cut -f1))"
