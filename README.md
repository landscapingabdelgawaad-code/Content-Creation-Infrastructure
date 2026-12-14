# 🎬 Content-Creation-Infrastructure

مستودع واحد فيه الأدوات **المجانية والمفتوحة المصدر** اللي بتغطي دورة صناعة المحتوى كاملة:
من الفكرة والبحث، للسكريبت، للتعليق الصوتي، للصور، للمونتاج، للترجمة، وللـ Shorts.

مفيش أداة مدفوعة. مفيش API بفلوس. مفيش اشتراك. كل حاجة بتشتغل على جهازك (لينكس) أو على سيرفر بتاعك،
والملفات بتاعتك بتفضل عندك.

---

## إيه اللي جوه

| المجلد | بيعمل إيه |
| --- | --- |
| [`Scripts`](Scripts/README.md) | توليد الأفكار، البحث، جمع المصادر، وكتابة السكريبت |
| [`Audio`](Audio/README.md) | تحويل النص لصوت (TTS)، تنضيف وتحسين الصوت، تفريغ الصوت لنص (Whisper) |
| [`Visuals`](Visuals/README.md) | توليد الصور، إزالة الخلفية، التكبير، المعالجة بالدفعات |
| [`Video_Automation`](Video_Automation/README.md) | المونتاج البرمجي، الترجمة، حرق الترجمة، إنتاج الفيديو |
| [`Workflows`](Workflows/README.md) | قوالب تشغيل جاهزة (سكريبتات شِل) تستدعيها بأمر واحد |
| [`docs`](docs/getting-started.md) | التثبيت من الأول، كتالوج الأدوات كامل، التراخيص، ومشاكل شائعة |

---

## الدورة الكاملة من الفكرة للنشر

```
1) فكرة + بحث        SearXNG · trafilatura · yt-dlp · Ollama
        ↓
2) سكريبت            Ollama (qwen/llama) · Fabric · llm · vale · LanguageTool
        ↓
3) تعليق صوتي        Piper / Kokoro / Coqui TTS   +   DeepFilterNet / ffmpeg loudnorm
        ↓
4) صور               Stable Diffusion WebUI / ComfyUI / diffusers   +   rembg + Real-ESRGAN
        ↓
5) مونتاج            FFmpeg · MoviePy · auto-editor   (أو Kdenlive لو عايز تشتغل بالماوس)
        ↓
6) تفريغ وترجمة      faster-whisper · Argos Translate / LibreTranslate
        ↓
7) مخرج نهائي        MP4 + SRT + Shorts عمودية  →  النشر
```

كل مرحلة ليها صفحة في المستودع فيها الأدوات، ترخيص كل أداة، وأمر التثبيت.

---

## التثبيت السريع

```bash
# 1) الأساسيات
sudo apt update && sudo apt install -y ffmpeg python3 python3-pip python3-venv git

# 2) بيئة بايثون معزولة
python3 -m venv ~/.venv/content && source ~/.venv/content/bin/activate

# 3) الأدوات الأساسية (تفريغ + مونتاج + صوت + ترجمة)
pip install -U faster-whisper moviepy pydub pillow argostranslate rembg auto-editor

# 4) تشييك إن كل حاجة شغالة
ffmpeg -version && python3 -c "import faster_whisper, moviepy, PIL; print('ok')"
```

تفاصيل أكتر (نماذج Whisper، الـ GPU، الخطوط العربية): [`docs/getting-started.md`](docs/getting-started.md)

---

## القوالب الجاهزة

كل اللي في `Workflows` بيشتغل على لينكس بمكتبات مجانية بس، وكل سكريبت بيطبع الـ usage بتاعه لو شغّلته من غير باراميترز.

| السكريبت | بيعمل إيه |
| --- | --- |
| `00-setup.sh` | يثبت ويأكد كل المتطلبات مرة واحدة |
| `01-images-to-video-with-voiceover.sh` | صور + تعليق صوتي ← فيديو كامل |
| `02-burn-subtitles.sh` | يحرق ملف ترجمة (SRT) على الفيديو بخط عربي مظبوط |
| `03-transcribe-video.sh` | يفرّغ فيديو/صوت لنص + SRT + VTT |
| `04-extract-shorts.sh` | يستخرج مقاطع قصيرة عمودية (9:16) من فيديو طويل |
| `05-tts-narration.sh` | نص ← تعليق صوتي (Piper عربي / Kokoro إنجليزي) |
| `06-full-episode-pipeline.sh` | الحلقة كاملة: صوت ← تفريغ ← ترجمة ← فيديو بترجمة محروقة |
| `07-remove-silence.sh` | يشيل السكتات والوقت الميت من الفيديو |
| `08-translate-subtitles.sh` | يترجم ملف SRT للعربي أو الإنجليزي أوفلاين |

مثال سريع:

```bash
./Workflows/01-images-to-video-with-voiceover.sh \
   -i project/images -a project/voice.wav -o project/out/episode01.mp4
```

---

## إزاي بنستخدمهم مع بعض (مشروع كامل)

**الهدف:** فيديو 10 دقايق عن موضوع + نسخة قصيرة عمودية للنشر.

1. **البحث:** `trafilatura` يسحب نص المقالات، و`Ollama` يلخصها ويطلع منها 10 أفكار.
2. **السكريبت:** `Fabric` أو `llm` مع نفس الموديل المحلي يكتب سكريبت بالعامية، و`vale` يظبط الأسلوب.
3. **الصوت:** `Workflows/05-tts-narration.sh` يطلع `voice.wav`، وبعده `ffmpeg` بـ `loudnorm` يظبط المنسوب.
4. **الصور:** كل نقطة في السكريبت ليها صورة (SD WebUI أو صور من عندك)، `rembg` يشيل الخلفيات، `Real-ESRGAN` يكبّرها.
5. **المونتاج:** `Workflows/01-images-to-video-with-voiceover.sh` يركّب الصور على الصوت.
6. **الترجمة:** `Workflows/03-transcribe-video.sh` يطلع SRT، و`08-translate-subtitles.sh` يترجمه، و`02-burn-subtitles.sh` يحرقه.
7. **Shorts:** `Workflows/04-extract-shorts.sh` يطلع 3 مقاطع عمودية جاهزة.

النتيجة في مجلد `out/`: فيديو أفقي + فيديو بترجمة + SRT + مقاطع عمودية.

---

## قواعد المستودع

- **مجاني 100%**: كل أداة هنا مفتوحة المصدر بترخيص حر (MIT / Apache-2.0 / GPL / LGPL / AGPL / MPL / Unlicense).
- **الأدوات الاختيارية اللي ترخيصها مش مفتوح بالكامل** مذكورة في [`docs/licenses.md`](docs/licenses.md) بتحذير واضح، ومش أساسية في أي Pipeline.
- **مفيش مفاتيح API مدفوعة**: كل الـ LLMs بتشتغل محليًا بـ Ollama، والترجمة أوفلاين بـ Argos Translate.
- **بياناتك عندك**: مفيش رفع لأي خدمة خارجية إلا لو إنت اختارت كده بنفسك.

---

## التراخيص

المستودع ده كتالوج وأوامر تشغيل، وكل أداة بتستدعيها ليها ترخيصها الخاص وبتتحمّل من مصدرها الرسمي.
اقرا [`docs/licenses.md`](docs/licenses.md) قبل أي استخدام تجاري، خصوصًا لـ Remotion ونماذج الترجمة.

## المساهمة

لو لقيت أداة مجانية كويسة ناقصة: افتح Issue فيها الاسم، لينك المستودع، الترخيص، وأمر التثبيت.
