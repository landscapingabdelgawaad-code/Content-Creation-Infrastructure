#!/usr/bin/env bash
# 02-burn-subtitles.sh - يحرق ملف ترجمة SRT على الفيديو بستايل مقروء للعربي.
set -euo pipefail

usage() {
  cat <<'EOF'
الاستخدام:
  02-burn-subtitles.sh -v <ملف الفيديو> -s <ملف SRT> -o <ملف المخرج> [خيارات]

خيارات:
      --font    اسم الخط، افتراضي "Noto Naskh Arabic"
      --size    حجم الخط، افتراضي 22
      --margin  المسافة من تحت، افتراضي 40
      --color   لون النص بصيغة ASS، افتراضي &H00FFFFFF (أبيض)
  -h, --help    المساعدة

مثال:
  02-burn-subtitles.sh -v out/ep.mp4 -s out/ep.srt -o out/ep_subbed.mp4 --size 24
EOF
}

VIDEO=""; SUBS=""; OUT=""; FONT="Noto Naskh Arabic"; SIZE="22"; MARGIN="40"; COLOR="&H00FFFFFF"

while [ $# -gt 0 ]; do
  case "$1" in
    -v|--video)  VIDEO="${2:-}"; shift 2 ;;
    -s|--subs)   SUBS="${2:-}";  shift 2 ;;
    -o|--output) OUT="${2:-}";   shift 2 ;;
    --font)      FONT="${2:-}";  shift 2 ;;
    --size)      SIZE="${2:-}";  shift 2 ;;
    --margin)    MARGIN="${2:-}"; shift 2 ;;
    --color)     COLOR="${2:-}"; shift 2 ;;
    -h|--help)   usage; exit 0 ;;
    *) echo "خيار غير معروف: $1" >&2; usage; exit 1 ;;
  esac
done

[ -n "$VIDEO" ] && [ -n "$SUBS" ] && [ -n "$OUT" ] || { usage; exit 1; }
[ -f "$VIDEO" ] || { echo "الفيديو مش موجود: $VIDEO" >&2; exit 1; }
[ -f "$SUBS" ]  || { echo "ملف الترجمة مش موجود: $SUBS" >&2; exit 1; }
command -v ffmpeg >/dev/null || { echo "ffmpeg مش متثبت: sudo apt install ffmpeg" >&2; exit 1; }

if command -v fc-list >/dev/null 2>&1; then
  if ! fc-list 2>/dev/null | grep -qi "${FONT%% *}"; then
    echo "تحذير: الخط '$FONT' مش متثبت. هيرجع للخط الافتراضي." >&2
    echo "        ثبته بـ: sudo apt install fonts-noto-naskh-arabic" >&2
  fi
fi

# تهريب مسار الملف لفلاتر ffmpeg
esc=$(printf '%s' "$SUBS" | sed -e 's/\\/\\\\/g' -e "s/'/\\\\'/g" -e 's/:/\\:/g')

style="FontName=${FONT},FontSize=${SIZE},PrimaryColour=${COLOR},OutlineColour=&H00000000,BorderStyle=1,Outline=2,Shadow=0,MarginV=${MARGIN},Alignment=2"

mkdir -p "$(dirname "$OUT")"
echo "بيحرق الترجمة: $SUBS على $VIDEO"
ffmpeg -y -hide_banner -loglevel error -i "$VIDEO" \
  -vf "subtitles='${esc}':force_style='${style}'" \
  -c:v libx264 -preset medium -crf 20 -pix_fmt yuv420p \
  -c:a copy -movflags +faststart "$OUT"

echo "تم: $OUT ($(du -h "$OUT" | cut -f1))"
