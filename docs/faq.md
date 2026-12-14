# ❓ أسئلة ومشاكل متكررة

## عام

**مفيش كارت شاشة، هل أقدر أشتغل؟**
أيوه. `faster-whisper` بـ `compute_type="int8"` شغال على CPU، و`stable-diffusion.cpp` بيولّد صور على CPU، وPiper بيشتغل realtime على Raspberry Pi.
الفرق بس في السرعة.

**الأدوات دي فعلاً مجانية للأبد؟**
كلها مفتوحة المصدر بتراخيص حرة (MIT / Apache / GPL / إلخ). مفيش اشتراك ومفيش مفاتيح API.
الاستثناء الوحيد اللي لازم تعرفه هو Remotion، وهو اختياري (شوف [`licenses.md`](licenses.md)).

**أقدر أشتغل على ويندوز؟**
أيوه بـ WSL2 (Ubuntu). السكريبتات في `Workflows` مكتوبة للينكس، وبشتغل زي ما هي جوه WSL.

**هل بياناتي بتطلع على الإنترنت؟**
لأ. كل الموديلات بتنزّل مرة واحدة على جهازك وبعدها الشغل أوفلاين. الأدوات الاختيارية (edge-tts وgTTS) بس هي اللي بتبعت نصك لخدمة خارجية.

---

## التفريغ (Whisper)

**التفريغ بطيء جدًا.**
1. جرّب `--model small` بدل `medium` أو `large`.
2. تأكد إنك على GPU لو متاح: `device="cuda", compute_type="float16"`.
3. حوّل الصوت لـ WAV 16kHz أحادي قبل التفريغ (ده بيوفر وقت).

**بيغلط في أسماء العلم والمصطلحات.**
استخدم `initial_prompt` فيه الأسماء الصح:

```python
model.transcribe("a.wav", language="ar",
                 initial_prompt="أسماء متكررة: عبدالجواد، لاندسكيبينج، Content Creation Infrastructure")
```

**بيقطّع الجمل غلط.**
شغّل `vad_filter=True` وخلي `vad_parameters=dict(min_silence_duration_ms=500)`، أو استخدم `stable-ts` للتوقيتات المستقرة.

**بيطلع نص فارغ.**
الصوت ممكن يكون منخفض جدًا أو فيه ضوضاء عالية. ظبطه الأول:

```bash
ffmpeg -i in.wav -af loudnorm=I=-16:TP=-1.5:LRA=11 -ar 16000 out.wav
```

---

## الترجمة والـ subtitles

**العربي طالع مربعات أو حروف مقطعة في الفيديو.**
1. نزّل خط عربي: `sudo apt install fonts-noto-naskh-arabic`.
2. مرّر اسم الخط في `force_style` زي ما في `02-burn-subtitles.sh`.
3. تأكد إن `libass` متثبت (بييجي مع ffmpeg من apt).

**الترجمة طويلة وبتطلع بره الشاشة.**
قلّل عدد الحروف في السطر (40-45 حرف للعربي)، أو استخدم `wrap_unicode` في Subtitle Edit، أو زوّد `MarginV`.

**الترجمة العربية بتبان مقلوبة في مشغل معين.**
المشكلة في المشغل مش في الملف. جرّب VLC أو mpv. لو الملف نفسه اتكتب غلط، تأكد من ترميز UTF-8.

**الترجمة من العربي للإنجليزي طلعت ضعيفة (أرقام مكررة أو كلام مش مفهوم).**
ده قياس فعلي من الاختبار: Argos كويس في **إنجليزي → عربي**، وضعيف في **عربي → إنجليزي** على جمل فيها أسماء.
الحلول: جرّب LibreTranslate، أو ترجم بموديل Ollama محلي، أو راجع السطور المترجمة يدويًا قبل النشر. متعتمدش على الترجمة الأوتوماتيك للعربي→إنجليزي من غير مراجعة.

**موديل `tiny` غلط في الكلمات العربية.**
`tiny` مناسب للتجربة السريعة بس. في اختبار حقيقي كتب "سنعة" بدل "صناعة". للشغل اللي هينشر استخدم `--model medium` أو `large-v3` مع `--prompt` فيه المصطلحات المتوقعة.

**Argos Translate مش بيلاقي موديل عربي.**
شغّل تحديث الفهرس الأول:

```bash
python3 -c "import argostranslate.package as p; p.update_package_index(); print([str(x) for x in p.get_available_packages()][:10])"
```

---

## الفيديو

**`-c copy` بيطلع فيديو بايظ بعد الدمج.**
الملفات لازم تكون بنفس الكوديك والمقاس ومعدل الفريمات. لو مختلفة، أعد الترميز:

```bash
ffmpeg -i a.mp4 -c:v libx264 -crf 20 -c:a aac a_norm.mp4
```

**حجم الفيديو كبير.**
زوّد الـ CRF (23-26 مناسب للنشر) واستخدم `-preset slow`:

```bash
ffmpeg -i in.mp4 -c:v libx264 -preset slow -crf 24 -c:a aac -b:a 128k out.mp4
```

**الصور بتبان ممدودة.**
`scale` لوحده بيمد. استخدم `force_original_aspect_ratio=decrease` مع `pad` (زي ما في `01-images-to-video-with-voiceover.sh`).

**محتاج فيديو عمودي من فيديو أفقي من غير ما أقص حاجة مهمة.**
استخدم الخلفية الضبابية (الوصفة في [`../Video_Automation/README.md`](../Video_Automation/README.md)).

---

## الصوت

**الصوت بيطلع واطي أو عالي أوي.**
`loudnorm` لمعيار النشر:

```bash
ffmpeg -i voice.wav -af loudnorm=I=-14:TP=-1.5:LRA=11 -ar 48000 out.wav
```

**فيه وش (noise) في الخلفية.**
`deepFilter voice.wav --output-dir cleaned/` وبعدها loudnorm. لو لسه، جرّب `afftdn=nf=-25`.

**Piper بيقرا العامية بشكل غريب.**
أصوات Piper متدربة على الفصحى. حلين: تكتب النص فصحى مبسطة، أو تستخدم Coqui XTTS مع عيّنة من صوتك (مع مراعاة حقوق الصوت).

---

## git والمستودع

**عايز أضيف أداة جديدة.**
افتح Issue أو Pull Request فيه: اسم الأداة، لينك المستودع، الترخيص (SPDX)، أمر التثبيت، وسطر عن استخدامها.

**الأمر مش شغال عندي وبيقول permission denied.**
```bash
chmod +x Workflows/*.sh
```
