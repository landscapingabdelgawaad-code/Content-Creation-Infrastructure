#!/usr/bin/env bash
# 03-transcribe-video.sh - يفرّغ فيديو أو صوت لنص + SRT + VTT باستخدام faster-whisper.
set -euo pipefail

usage() {
  cat <<'EOF'
الاستخدام:
  03-transcribe-video.sh -i <ملف فيديو أو صوت> -o <مجلد المخرج> [خيارات]

خيارات:
      --model   tiny | small | medium | large-v3   (افتراضي medium)
      --lang    كود اللغة زي ar أو en، أو auto للكشف التلقائي (افتراضي auto)
      --formats srt,txt,vtt  (افتراضي srt,txt)
      --prompt  نص تمهيدي فيه أسماء العلم والمصطلحات لتحسين الدقة
      --device  cpu | cuda (افتراضي cpu)
  -h, --help    المساعدة

مثال:
  03-transcribe-video.sh -i out/ep.mp4 -o out --lang ar --model medium
EOF
}

INPUT=""; OUTDIR="."; MODEL="medium"; LANG_CODE="auto"; FORMATS="srt,txt"; PROMPT=""; DEVICE="cpu"

while [ $# -gt 0 ]; do
  case "$1" in
    -i|--input)   INPUT="${2:-}"; shift 2 ;;
    -o|--output)  OUTDIR="${2:-}"; shift 2 ;;
    --model)      MODEL="${2:-}"; shift 2 ;;
    --lang)       LANG_CODE="${2:-}"; shift 2 ;;
    --formats)    FORMATS="${2:-}"; shift 2 ;;
    --prompt)     PROMPT="${2:-}"; shift 2 ;;
    --device)     DEVICE="${2:-}"; shift 2 ;;
    -h|--help)    usage; exit 0 ;;
    *) echo "خيار غير معروف: $1" >&2; usage; exit 1 ;;
  esac
done

[ -n "$INPUT" ] || { usage; exit 1; }
[ -f "$INPUT" ] || { echo "الملف مش موجود: $INPUT" >&2; exit 1; }
command -v ffmpeg >/dev/null || { echo "ffmpeg مش متثبت: sudo apt install ffmpeg" >&2; exit 1; }

PY="python3"
[ -x "${HOME}/.venv/content/bin/python" ] && PY="${HOME}/.venv/content/bin/python"
"$PY" -c "import faster_whisper" 2>/dev/null || {
  echo "faster-whisper مش متثبت. شغّل:" >&2
  echo "  source ~/.venv/content/bin/activate && pip install faster-whisper" >&2
  exit 1
}

mkdir -p "$OUTDIR"
base=$(basename "$INPUT"); base="${base%.*}"
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
wav="$tmpdir/audio16k.wav"

echo "بيستخرج الصوت..."
ffmpeg -y -hide_banner -loglevel error -i "$INPUT" -vn -ac 1 -ar 16000 "$wav"

cat > "$tmpdir/run.py" <<'PY'
import os, sys, json
from faster_whisper import WhisperModel

wav      = sys.argv[1]
outbase  = sys.argv[2]
model_sz = sys.argv[3]
lang     = sys.argv[4]
prompt   = sys.argv[5]
device   = sys.argv[6]
formats  = sys.argv[7].split(",")

compute = "float16" if device == "cuda" else "int8"
model = WhisperModel(model_sz, device=device, compute_type=compute)
segments, info = model.transcribe(
    wav,
    language=None if lang in ("auto", "") else lang,
    initial_prompt=prompt or None,
    vad_filter=True,
    vad_parameters=dict(min_silence_duration_ms=500),
    beam_size=5,
    condition_on_previous_text=False,   # بيمنع تكرار الجمل في الموديلات الصغيرة
    no_speech_threshold=0.6,
)

def ts_srt(t):
    h = int(t // 3600); m = int((t % 3600) // 60); s = int(t % 60); ms = int(round((t - int(t)) * 1000))
    return f"{h:02d}:{m:02d}:{s:02d},{ms:03d}"

def ts_vtt(t):
    return ts_srt(t).replace(",", ".")

rows = []
for i, seg in enumerate(segments, 1):
    text = seg.text.strip()
    if text:
        rows.append((i, seg.start, seg.end, text))

print(f"اللغة المكتشفة: {info.language} (ثقة {info.language_probability:.2f}) | عدد المقاطع: {len(rows)}", file=sys.stderr)

if "srt" in formats:
    with open(outbase + ".srt", "w", encoding="utf-8") as f:
        for i, a, b, text in rows:
            f.write(f"{i}\n{ts_srt(a)} --> {ts_srt(b)}\n{text}\n\n")

if "vtt" in formats:
    with open(outbase + ".vtt", "w", encoding="utf-8") as f:
        f.write("WEBVTT\n\n")
        for i, a, b, text in rows:
            f.write(f"{ts_vtt(a)} --> {ts_vtt(b)}\n{text}\n\n")

if "txt" in formats:
    with open(outbase + ".txt", "w", encoding="utf-8") as f:
        for _, _, _, text in rows:
            f.write(text + "\n")

if "json" in formats:
    with open(outbase + ".json", "w", encoding="utf-8") as f:
        json.dump([{"start": a, "end": b, "text": t} for _, a, b, t in rows], f, ensure_ascii=False, indent=2)

print(f"مقاطع: {len(rows)}")
PY

echo "بيفرّغ بموديل $MODEL على $DEVICE ..."
"$PY" "$tmpdir/run.py" "$wav" "$OUTDIR/$base" "$MODEL" "$LANG_CODE" "$PROMPT" "$DEVICE" "$FORMATS"

echo "الملفات الناتجة:"
for f in "$OUTDIR/$base".srt "$OUTDIR/$base".txt "$OUTDIR/$base".vtt "$OUTDIR/$base".json; do
  if [ -f "$f" ]; then
    echo "  - $f ($(du -h "$f" | cut -f1))"
  fi
done
