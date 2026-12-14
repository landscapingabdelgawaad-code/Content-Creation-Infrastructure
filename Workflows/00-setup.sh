#!/usr/bin/env bash
# 00-setup.sh - يتأكد من كل المتطلبات مرة واحدة، ويثبت اللي ناقص لو طلبت.
set -euo pipefail

VENV="${HOME}/.venv/content"
INSTALL=0

usage() {
  cat <<'EOF'
الاستخدام:
  00-setup.sh [--install]

  من غير خيارات: بيتأكد من الأدوات بس ويقولك الناقص.
  --install    : بينشئ بيئة بايثون في ~/.venv/content ويثبت الحزم الناقصة.
EOF
}

for arg in "$@"; do
  case "$arg" in
    --install) INSTALL=1 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "خيار غير معروف: $arg"; usage; exit 1 ;;
  esac
done

ok=0; missing=0
say_ok()   { printf '  \033[32m✅\033[0m %s\n' "$1"; ok=$((ok+1)); }
say_miss() { printf '  \033[31m❌\033[0m %s  ← %s\n' "$1" "$2"; missing=$((missing+1)); }
say_warn() { printf '  \033[33m⚠️ \033[0m %s  ← %s\n' "$1" "$2"; }

echo "== أدوات النظام =="
command -v ffmpeg  >/dev/null 2>&1 && say_ok "ffmpeg ($(ffmpeg -version 2>/dev/null | head -1 | cut -d' ' -f3))" \
  || say_miss "ffmpeg" "sudo apt install ffmpeg"
command -v ffprobe >/dev/null 2>&1 && say_ok "ffprobe" || say_miss "ffprobe" "sudo apt install ffmpeg"
command -v python3 >/dev/null 2>&1 && say_ok "python3 ($(python3 --version 2>&1 | cut -d' ' -f2))" \
  || say_miss "python3" "sudo apt install python3 python3-venv"

if command -v fc-list >/dev/null 2>&1; then
  if fc-list 2>/dev/null | grep -qiE 'Noto Naskh Arabic|Amiri|Cairo'; then
    say_ok "خط عربي متاح"
  else
    say_warn "خط عربي" "sudo apt install fonts-noto-naskh-arabic"
  fi
fi

if [ "$INSTALL" -eq 1 ]; then
  echo "== بيئة بايثون =="
  if [ ! -d "$VENV" ]; then
    python3 -m venv "$VENV"
    echo "  اتعملت بيئة في $VENV"
  else
    echo "  البيئة موجودة: $VENV"
  fi
  # shellcheck disable=SC1091
  source "$VENV/bin/activate"
  pip install -U pip wheel >/dev/null
  echo "  بينزّل الحزم الأساسية..."
  pip install -U faster-whisper moviepy pydub pillow argostranslate auto-editor >/dev/null
  echo "  الحزم الأساسية اتثبتت"
fi

PY="python3"
if [ -x "$VENV/bin/python" ]; then PY="$VENV/bin/python"; fi

echo "== حزم بايثون =="
check_py() {
  local mod="$1" hint="$2"
  if "$PY" -c "import $mod" >/dev/null 2>&1; then say_ok "$mod"; else say_miss "$mod" "$hint"; fi
}
check_py faster_whisper "pip install faster-whisper"
check_py moviepy        "pip install moviepy"
check_py PIL            "pip install pillow"
check_py argostranslate "pip install argostranslate"
check_py auto_editor    "pip install auto-editor"

echo
if [ "$missing" -eq 0 ]; then
  printf '\033[32mكل حاجة تمام. ابدأ من Workflows/README.md\033[0m\n'
else
  printf '\033[33mفيه %d حاجة ناقصة. شغّل: ./Workflows/00-setup.sh --install\033[0m\n' "$missing"
fi
