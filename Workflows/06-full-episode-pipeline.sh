#!/usr/bin/env bash
# 06-full-episode-pipeline.sh - الحلقة كاملة: نص ← صوت ← فيديو ← تفريغ ← ترجمة ← حرق الترجمة ← shorts.
set -euo pipefail

usage() {
  cat <<'EOF'
الاستخدام:
  06-full-episode-pipeline.sh -s <سكريبت> -i <مجلد الصور> -o <مجلد المخرج> [خيارات]

خيارات:
      --lang      لغة التعليق الصوتي (ar | en) افتراضي ar
      --model     موديل التفريغ (tiny|small|medium|large-v3) افتراضي medium
      --engine    محرك الصوت (piper|kokoro|espeak) افتراضي piper
      --voice     الصوت (مسار موديل Piper أو اسم صوت Kokoro)
      --shorts    عدد المقاطع العمودية، افتراضي 0 (مفيش)
      --skip-tts  لو عندك ملف صوت جاهز، مرره بـ --audio
      --audio     ملف صوت جاهز بدل التوليد
      --no-translate  متترجمش الترجمة (تفضل بلغة التعليق)
      --download  ينزّل موديل Piper لو مش موجود
  -h, --help      المساعدة

مثال:
  06-full-episode-pipeline.sh -s script.md -i project/images -o project/out --lang ar --shorts 2
EOF
}

SCRIPT_TXT=""; IMAGES=""; OUTDIR=""; LANG_CODE="ar"; MODEL="medium"; ENGINE="piper"; VOICE=""
SHORTS=0; AUDIO_IN=""; TRANSLATE=1; DOWNLOAD=""

while [ $# -gt 0 ]; do
  case "$1" in
    -s|--script)    SCRIPT_TXT="${2:-}"; shift 2 ;;
    -i|--images)    IMAGES="${2:-}"; shift 2 ;;
    -o|--output)    OUTDIR="${2:-}"; shift 2 ;;
    --lang)         LANG_CODE="${2:-}"; shift 2 ;;
    --model)        MODEL="${2:-}"; shift 2 ;;
    --engine)       ENGINE="${2:-}"; shift 2 ;;
    --voice)        VOICE="${2:-}"; shift 2 ;;
    --shorts)       SHORTS="${2:-}"; shift 2 ;;
    --audio)        AUDIO_IN="${2:-}"; shift 2 ;;
    --no-translate) TRANSLATE=0; shift ;;
    --download)     DOWNLOAD="--download"; shift ;;
    -h|--help)      usage; exit 0 ;;
    *) echo "خيار غير معروف: $1" >&2; usage; exit 1 ;;
  esac
done

[ -n "$OUTDIR" ] || { usage; exit 1; }
[ -n "$AUDIO_IN" ] || [ -n "$SCRIPT_TXT" ] || { echo "محتاج -s (سكريبت) أو --audio (ملف صوت جاهز)" >&2; exit 1; }
[ -z "$IMAGES" ] || [ -d "$IMAGES" ] || { echo "مجلد الصور مش موجود: $IMAGES" >&2; exit 1; }

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
mkdir -p "$OUTDIR"
OUTDIR="$(cd "$OUTDIR" && pwd)"
AUDIO="$OUTDIR/voice.wav"
VIDEO="$OUTDIR/episode.mp4"
SRT="$OUTDIR/episode.srt"
VIDEO_SUB="$OUTDIR/episode_subbed.mp4"

step() { printf '\n\033[36m== %s\033[0m\n' "$1"; }

# 1) الصوت
if [ -n "$AUDIO_IN" ]; then
  step "1/5 نسخ الصوت الجاهز"
  cp "$AUDIO_IN" "$AUDIO"
else
  step "1/5 توليد التعليق الصوتي ($ENGINE)"
  bash "$HERE/05-tts-narration.sh" -t "$SCRIPT_TXT" -o "$AUDIO" --engine "$ENGINE" ${VOICE:+--voice "$VOICE"} --norm $DOWNLOAD
fi

# 2) الفيديو
if [ -n "$IMAGES" ]; then
  step "2/5 تركيب الصور على الصوت"
  bash "$HERE/01-images-to-video-with-voiceover.sh" -i "$IMAGES" -a "$AUDIO" -o "$VIDEO" --fade
else
  step "2/5 مفيش صور، هنشتغل على الصوت بس"
  ffmpeg -y -hide_banner -loglevel error -f lavfi -i color=c=0x101820:s=1920x1080:r=30 \
    -i "$AUDIO" -shortest -c:v libx264 -preset veryfast -crf 22 -c:a aac "$VIDEO"
fi

# 3) التفريغ
step "3/5 تفريغ الصوت لترجمة"
bash "$HERE/03-transcribe-video.sh" -i "$VIDEO" -o "$OUTDIR" --model "$MODEL" --lang "$LANG_CODE" --formats srt,txt

# 4) الترجمة + الحرق
if [ "$TRANSLATE" -eq 1 ]; then
  if [ "$LANG_CODE" = "ar" ]; then FROM="ar"; TO="en"; else FROM="en"; TO="ar"; fi
  step "4/5 ترجمة الترجمة ($FROM → $TO)"
  if bash "$HERE/08-translate-subtitles.sh" -i "$SRT" -o "$OUTDIR/episode_${TO}.srt" --from "$FROM" --to "$TO" --install-model; then
    SRT_TR="$OUTDIR/episode_${TO}.srt"
  else
    echo "الترجمة فشلت (موديل Argos مش متثبت؟). هنحرق الترجمة الأصلية." >&2
    SRT_TR="$SRT"
  fi
else
  SRT_TR="$SRT"
fi

step "5/5 حرق الترجمة على الفيديو"
bash "$HERE/02-burn-subtitles.sh" -v "$VIDEO" -s "$SRT_TR" -o "$VIDEO_SUB"

# shorts
if [ "$SHORTS" -gt 0 ]; then
  step "إضافي: استخراج $SHORTS مقطع عمودي"
  bash "$HERE/04-extract-shorts.sh" -i "$VIDEO" -o "$OUTDIR/shorts" --count "$SHORTS" --length 45 || \
    echo "مش قادر يستخرج shorts (الفيديو قصير؟)" >&2
fi

echo
echo "== النتيجة في $OUTDIR =="
ls -lh "$OUTDIR" | tail -n +2
