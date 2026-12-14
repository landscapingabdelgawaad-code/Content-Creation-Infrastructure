#!/usr/bin/env bash
# 01-images-to-video-with-voiceover.sh
# ياخد مجلد صور + ملف صوت، ويطلع فيديو بكل صورة ظاهرة مدة متساوية على طول التعليق الصوتي.
set -euo pipefail

usage() {
  cat <<'EOF'
الاستخدام:
  01-images-to-video-with-voiceover.sh -i <مجلد الصور> -a <ملف الصوت> -o <ملف المخرج> [خيارات]

خيارات:
  -r, --resolution   مقاس الفيديو، افتراضي 1920x1080
  -f, --fps          عدد الفريمات، افتراضي 30
  -e, --ext          امتدادات الصور، افتراضي "jpg jpeg png webp"
      --fade         تعتيم ناعم (fade to black) بين الصور
  -h, --help         المساعدة

مثال:
  01-images-to-video-with-voiceover.sh -i project/images -a project/voice.wav -o project/out/ep.mp4 --fade
EOF
}

IMAGES=""; AUDIO=""; OUT=""; RES="1920x1080"; FPS="30"; EXTS="jpg jpeg png webp"; FADE=0

while [ $# -gt 0 ]; do
  case "$1" in
    -i|--images)     IMAGES="${2:-}"; shift 2 ;;
    -a|--audio)      AUDIO="${2:-}"; shift 2 ;;
    -o|--output)     OUT="${2:-}"; shift 2 ;;
    -r|--resolution) RES="${2:-}"; shift 2 ;;
    -f|--fps)        FPS="${2:-}"; shift 2 ;;
    -e|--ext)        EXTS="${2:-}"; shift 2 ;;
    --fade)          FADE=1; shift ;;
    -h|--help)       usage; exit 0 ;;
    *) echo "خيار غير معروف: $1" >&2; usage; exit 1 ;;
  esac
done

[ -n "$IMAGES" ] && [ -n "$AUDIO" ] && [ -n "$OUT" ] || { usage; exit 1; }
[ -d "$IMAGES" ] || { echo "مجلد الصور مش موجود: $IMAGES" >&2; exit 1; }
[ -f "$AUDIO" ]  || { echo "ملف الصوت مش موجود: $AUDIO" >&2; exit 1; }
command -v ffmpeg  >/dev/null || { echo "ffmpeg مش متثبت: sudo apt install ffmpeg" >&2; exit 1; }
command -v ffprobe >/dev/null || { echo "ffprobe مش متثبت: sudo apt install ffmpeg" >&2; exit 1; }

# جمع الصور مرتبة
shopt -s nullglob
files=()
for e in $EXTS; do
  for f in "$IMAGES"/*."$e" "$IMAGES"/*."${e^^}"; do
    if [ -f "$f" ]; then files+=("$f"); fi
  done
done
shopt -u nullglob
[ "${#files[@]}" -gt 0 ] || { echo "مفيش صور في $IMAGES بالامتدادات: $EXTS" >&2; exit 1; }
IFS=$'\n' files=($(printf '%s\n' "${files[@]}" | LC_ALL=C sort))
unset IFS

count=${#files[@]}
dur=$(ffprobe -v error -show_entries format=duration -of default=nw=1:nk=1 "$AUDIO")
per=$(awk -v d="$dur" -v n="$count" 'BEGIN{printf "%.3f", d/n}')

W="${RES%x*}"; H="${RES#*x}"
mkdir -p "$(dirname "$OUT")"
tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpdir"' EXIT

echo "صور: $count | مدة الصوت: ${dur}s | كل صورة: ${per}s | مقاس: $RES"

if [ "$FADE" -eq 1 ]; then
  # تعتيم 0.4 ثانية في أول وآخر كل صورة
  fd=0.4
  [ "$(awk -v p="$per" -v f="$fd" 'BEGIN{print (p > 2*f) ? 1 : 0}')" = "1" ] || fd=0.15
  inputs=(); filters=""; concat_in=""
  i=0
  for f in "${files[@]}"; do
    inputs+=(-loop 1 -t "$per" -i "$f")
    st=$(awk -v p="$per" -v f="$fd" 'BEGIN{printf "%.3f", p-f}')
    filters+="[$i:v]scale=${W}:${H}:force_original_aspect_ratio=decrease,pad=${W}:${H}:(ow-iw)/2:(oh-ih)/2:color=black,fps=${FPS},setsar=1,fade=t=in:st=0:d=${fd},fade=t=out:st=${st}:d=${fd}[v$i];"
    concat_in+="[v$i]"
    i=$((i+1))
  done
  filters+="${concat_in}concat=n=${count}:v=1:a=0[vout]"
  ffmpeg -y -hide_banner -loglevel error "${inputs[@]}" -i "$AUDIO" \
    -filter_complex "$filters" -map "[vout]" -map "$((count)):a" \
    -c:v libx264 -preset medium -crf 20 -pix_fmt yuv420p -r "$FPS" \
    -c:a aac -b:a 192k -shortest -movflags +faststart "$OUT"
else
  list="$tmpdir/list.txt"
  : > "$list"
  for f in "${files[@]}"; do
    printf "file '%s'\nduration %s\n" "$(printf '%s' "$f" | sed "s/'/'\\\\''/g")" "$per" >> "$list"
  done
  # آخر صورة مكررة عشان concat demuxer يحترم مدة آخر عنصر
  printf "file '%s'\n" "$(printf '%s' "${files[-1]}" | sed "s/'/'\\\\''/g")" >> "$list"

  ffmpeg -y -hide_banner -loglevel error -f concat -safe 0 -i "$list" -i "$AUDIO" \
    -vf "scale=${W}:${H}:force_original_aspect_ratio=decrease,pad=${W}:${H}:(ow-iw)/2:(oh-ih)/2:color=black,fps=${FPS},setsar=1,format=yuv420p" \
    -c:v libx264 -preset medium -crf 20 -r "$FPS" \
    -c:a aac -b:a 192k -shortest -movflags +faststart "$OUT"
fi

size=$(du -h "$OUT" | cut -f1)
outdur=$(ffprobe -v error -show_entries format=duration -of default=nw=1:nk=1 "$OUT")
echo "تم: $OUT (${size}، ${outdur}s)"
