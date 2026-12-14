#!/usr/bin/env bash
# 04-extract-shorts.sh - يستخرج مقاطع قصيرة عمودية 9:16 من فيديو طويل.
set -euo pipefail

usage() {
  cat <<'EOF'
الاستخدام:
  04-extract-shorts.sh -i <فيديو> -o <مجلد المخرج> [خيارات]

خيارات:
      --count    عدد المقاطع لو مش محدد أوقات، افتراضي 3
      --length   طول المقطع بالثواني، افتراضي 45
      --at       أوقات البداية مفصولة بفاصلة زي "00:30,02:10,05:45"
      --size     مقاس المخرج، افتراضي 1080x1920
      --blur     خلفية ضبابية بدل الاقتصاص الحاد (أحسن لو الفيديو أفقي وفيه نص)
  -h, --help     المساعدة

مثال:
  04-extract-shorts.sh -i out/ep.mp4 -o out/shorts --count 3 --length 45
EOF
}

INPUT=""; OUTDIR="shorts"; COUNT=3; LENGTH=45; AT=""; SIZE="1080x1920"; BLUR=0

while [ $# -gt 0 ]; do
  case "$1" in
    -i|--input)  INPUT="${2:-}"; shift 2 ;;
    -o|--output) OUTDIR="${2:-}"; shift 2 ;;
    --count)     COUNT="${2:-}"; shift 2 ;;
    --length)    LENGTH="${2:-}"; shift 2 ;;
    --at)        AT="${2:-}"; shift 2 ;;
    --size)      SIZE="${2:-}"; shift 2 ;;
    --blur)      BLUR=1; shift ;;
    -h|--help)   usage; exit 0 ;;
    *) echo "خيار غير معروف: $1" >&2; usage; exit 1 ;;
  esac
done

[ -n "$INPUT" ] || { usage; exit 1; }
[ -f "$INPUT" ] || { echo "الفيديو مش موجود: $INPUT" >&2; exit 1; }
command -v ffmpeg  >/dev/null || { echo "ffmpeg مش متثبت" >&2; exit 1; }
command -v ffprobe >/dev/null || { echo "ffprobe مش متثبت" >&2; exit 1; }

total=$(ffprobe -v error -show_entries format=duration -of default=nw=1:nk=1 "$INPUT")
total_i=$(awk -v d="$total" 'BEGIN{printf "%d", d}')
[ "$total_i" -gt "$LENGTH" ] || { echo "الفيديو أقصر من طول المقطع ($total_i < $LENGTH)" >&2; exit 1; }

mkdir -p "$OUTDIR"
W="${SIZE%x*}"; H="${SIZE#*x}"

starts=()
if [ -n "$AT" ]; then
  IFS=',' read -r -a starts <<< "$AT"
else
  # توزيع الأوقات على الفيديو مع ترك 5% في الأول و5% في الآخر
  usable=$(( total_i - LENGTH ))
  for i in $(seq 1 "$COUNT"); do
    s=$(awk -v u="$usable" -v n="$COUNT" -v i="$i" 'BEGIN{printf "%d", (u*(i-1))/(n==1?1:n-1) + (u*0.05)}')
    starts+=("$s")
  done
fi

n=0
for s in "${starts[@]}"; do
  n=$((n+1))
  out=$(printf "%s/short_%02d.mp4" "$OUTDIR" "$n")
  if [ "$BLUR" -eq 1 ]; then
    fc="[0:v]scale=${W}:${H}:force_original_aspect_ratio=increase,crop=${W}:${H},gblur=sigma=25[bg];[0:v]scale=${W}:-2[fg];[bg][fg]overlay=(W-w)/2:(H-h)/2[v]"
  else
    fc="[0:v]crop='min(iw,ih*${W}/${H})':ih,scale=${W}:${H}:force_original_aspect_ratio=increase,crop=${W}:${H}[v]"
  fi
  st=$(awk -v t="$s" 'BEGIN{printf "%02d:%02d:%02d", int(t/3600), int((t%3600)/60), int(t%60)}')
  echo "مقطع $n من $st لمدة ${LENGTH}s → $out"
  ffmpeg -y -hide_banner -loglevel error -ss "$s" -t "$LENGTH" -i "$INPUT" \
    -filter_complex "$fc" -map "[v]" -map 0:a? \
    -c:v libx264 -preset medium -crf 20 -pix_fmt yuv420p \
    -c:a aac -b:a 160k -movflags +faststart "$out"
done

echo "تم استخراج $n مقطع في $OUTDIR"
ls -lh "$OUTDIR" | tail -n +2
