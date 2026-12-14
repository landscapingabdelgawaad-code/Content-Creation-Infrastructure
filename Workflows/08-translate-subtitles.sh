#!/usr/bin/env bash
# 08-translate-subtitles.sh - يترجم ملف SRT أوفلاين باستخدام Argos Translate.
set -euo pipefail

usage() {
  cat <<'EOF'
الاستخدام:
  08-translate-subtitles.sh -i <ملف SRT> -o <ملف SRT المترجم> --from <لغة> --to <لغة> [خيارات]

خيارات:
      --from   كود اللغة الأصلية، افتراضي en
      --to     كود اللغة المترجمة، افتراضي ar
      --install-model  ينزّل موديل الترجمة لو مش موجود
  -h, --help   المساعدة

مثال:
  08-translate-subtitles.sh -i out/ep.srt -o out/ep_ar.srt --from en --to ar --install-model
EOF
}

IN=""; OUT=""; FROM="en"; TO="ar"; INSTALL=0

while [ $# -gt 0 ]; do
  case "$1" in
    -i|--input)       IN="${2:-}"; shift 2 ;;
    -o|--output)      OUT="${2:-}"; shift 2 ;;
    --from)           FROM="${2:-}"; shift 2 ;;
    --to)             TO="${2:-}"; shift 2 ;;
    --install-model)  INSTALL=1; shift ;;
    -h|--help)        usage; exit 0 ;;
    *) echo "خيار غير معروف: $1" >&2; usage; exit 1 ;;
  esac
done

[ -n "$IN" ] && [ -n "$OUT" ] || { usage; exit 1; }
[ -f "$IN" ] || { echo "الملف مش موجود: $IN" >&2; exit 1; }

PY="python3"
[ -x "${HOME}/.venv/content/bin/python" ] && PY="${HOME}/.venv/content/bin/python"
"$PY" -c "import argostranslate" 2>/dev/null || {
  echo "argostranslate مش متثبت. شغّل:" >&2
  echo "  source ~/.venv/content/bin/activate && pip install argostranslate" >&2
  exit 1
}

mkdir -p "$(dirname "$OUT")"

"$PY" - "$IN" "$OUT" "$FROM" "$TO" "$INSTALL" <<'PY'
import sys, os, re
import argostranslate.package as pkg
import argostranslate.translate as tr

src, dst, frm, to, install = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4], sys.argv[5] == "1"

def find_pair():
    for lang in tr.get_installed_languages():
        if lang.code == frm:
            for t in lang.translations_from:
                if t.to_lang.code == to:
                    return t
    return None

translation = find_pair()
if translation is None and install:
    print("بينزّل موديل الترجمة...", file=sys.stderr)
    pkg.update_package_index()
    cands = [p for p in pkg.get_available_packages() if p.from_code == frm and p.to_code == to]
    if not cands:
        sys.exit(f"مفيش موديل متاح لـ {frm} → {to}")
    pkg.install_from_path(cands[0].download())
    translation = find_pair()

if translation is None:
    sys.exit(f"موديل {frm} → {to} مش متثبت. شغّل السكريبت بـ --install-model")

def translate(text):
    text = text.strip()
    if not text:
        return text
    return translation.translate(text)

raw = open(src, encoding="utf-8-sig").read().replace("\r\n", "\n")
blocks = re.split(r"\n\s*\n", raw.strip())
out_blocks = []
count = 0
for b in blocks:
    lines = [l for l in b.split("\n") if l.strip() != ""]
    if len(lines) < 3:
        out_blocks.append(b)
        continue
    idx, timing = lines[0], lines[1]
    body = " ".join(lines[2:])
    out_blocks.append(f"{idx}\n{timing}\n{translate(body)}")
    count += 1

open(dst, "w", encoding="utf-8").write("\n\n".join(out_blocks) + "\n")
print(f"اترجمت {count} جملة → {dst}", file=sys.stderr)
PY

echo "تم: $OUT ($(wc -l < "$OUT") سطر)"
