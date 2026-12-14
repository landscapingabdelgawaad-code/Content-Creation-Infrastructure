# 🚀 التثبيت من الأول

الخطوات دي مكتوبة للينكس (Ubuntu/Debian). على ماك نفس الفكرة بـ `brew`، وعلى ويندوز استخدم WSL2.

---

## 1) متطلبات الجهاز

| الحاجة | الحد الأدنى | المريح |
| --- | --- | --- |
| نظام | Ubuntu 22.04+ / Debian 12+ | نفس الحاجة |
| رام | 8 GB | 16 GB+ |
| مساحة | 20 GB | 100 GB+ (الموديلات بتاخد مكان) |
| معالج | أي CPU حديث | CPU 8 cores+ |
| كارت شاشة | مش شرط | NVIDIA بـ 8GB VRAM+ (أسرع 5-10 مرات في Whisper والصور) |

---

## 2) الأساسيات

```bash
sudo apt update
sudo apt install -y ffmpeg python3 python3-pip python3-venv git curl \
                    imagemagick sox espeak-ng fonts-noto-core fonts-noto-naskh-arabic
```

- `ffmpeg`: محرك كل حاجة في الفيديو.
- `fonts-noto-naskh-arabic`: خط عربي واضح للترجمة المحروقة.
- `sox` و`imagemagick`: أدوات سطر أوامر للصوت والصور.

**تحقق:**

```bash
ffmpeg -version | head -1
ffprobe -version | head -1
python3 --version        # لازم 3.10 أو أحدث
```

---

## 3) بيئة بايثون معزولة

```bash
python3 -m venv ~/.venv/content
source ~/.venv/content/bin/activate
pip install -U pip wheel
```

> كل مرة تفتح تيرمنال جديد: `source ~/.venv/content/bin/activate`

### الأدوات الأساسية

```bash
pip install -U faster-whisper        # تفريغ الصوت
pip install -U moviepy pydub pillow  # مونتاج وصوت وصور
pip install -U argostranslate        # ترجمة أوفلاين
pip install -U auto-editor           # إزالة السكتات
pip install -U "rembg[cli]"          # إزالة الخلفية
pip install -U trafilatura yt-dlp    # بحث وتجميع مصادر
```

### الأدوات الاختيارية

```bash
pip install -U piper-tts             # TTS عربي
pip install -U kokoro soundfile      # TTS إنجليزي
pip install -U openai-whisper        # Whisper الأصلي
pip install -U realesrgan            # تكبير الصور
```

---

## 4) نماذج Whisper

بتنزّل أوتوماتيك أول مرة تستخدمها، وبتتحفظ في `~/.cache/huggingface`. لو عايز تنزّلها مقدمًا:

| الموديل | الحجم | الوقت على CPU (10 دقايق صوت) | الاستخدام |
| --- | --- | --- | --- |
| `tiny` | ~75 MB | دقيقة تقريبًا | تجربة سريعة |
| `small` | ~480 MB | 3-5 دقايق | مسودة |
| `medium` | ~1.5 GB | 8-15 دقيقة | استخدام يومي |
| `large-v3` | ~3 GB | 20-40 دقيقة | أفضل دقة للعربي |

```bash
python3 -c "from faster_whisper import WhisperModel; WhisperModel('medium')"
```

---

## 5) موديل لغوي محلي (للكتابة والأفكار)

```bash
curl -fsSL https://ollama.com/install.sh | sh
ollama pull qwen2.5:7b
ollama run qwen2.5:7b "اكتب لي 5 أفكار فيديو عن الزراعة المنزلية"
```

---

## 6) صوت عربي لـ Piper

```bash
mkdir -p ~/voices && cd ~/voices
curl -LO https://huggingface.co/rhasspy/piper-voices/resolve/main/ar/ar_JO/kareem/medium/ar_JO-kareem-medium.onnx
curl -LO https://huggingface.co/rhasspy/piper-voices/resolve/main/ar/ar_JO/kareem/medium/ar_JO-kareem-medium.onnx.json
echo "اختبار الصوت العربي" | piper --model ar_JO-kareem-medium.onnx --output_file test.wav
```

---

## 7) تشييك نهائي

```bash
./Workflows/00-setup.sh
```

لو كله تمام هتلاقي في الآخر:

```
✅ ffmpeg
✅ ffprobe
✅ python3
✅ faster_whisper
✅ moviepy
✅ PIL
⚠️  argostranslate (اختياري)
```

---

## 8) ترتيب مجلد المشروع

```
project/
├── research/     # مصادر ونصوص خام
├── script.md     # السكريبت
├── images/       # صور الحلقة
├── audio/        # التعليق الصوتي
└── out/          # الملفات النهائية
```

```bash
mkdir -p project/{research,images,audio,out}
```

---

## مشاكل شائعة أول مرة

| المشكلة | الحل |
| --- | --- |
| `ffmpeg: command not found` | `sudo apt install ffmpeg` |
| `No module named faster_whisper` | البيئة مش مفعّلة: `source ~/.venv/content/bin/activate` |
| الترجمة العربية طالعة مربعات | ناقص خط: `sudo apt install fonts-noto-naskh-arabic` |
| Whisper بطيء جدًا | استخدم `--model small` أو شغّل على GPU |
| `Killed` أثناء التفريغ | الرام قليلة: استخدم موديل أصغر أو `compute_type="int8"` |
