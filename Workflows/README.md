# 🛠️ Workflows — قوالب تشغيل جاهزة

سكريبتات شِل (bash) بتشتغل على لينكس بمكتبات مجانية بس. كل سكريبت:

- بيطبع شرح الاستخدام لو شغّلته من غير باراميترز.
- بيتأكد من المتطلبات قبل ما يبدأ، وبيقولهالك بالعربي لو ناقصة.
- بيشتغل على ملفاتك من غير ما يعدّل الأصل (بيكتب في مجلد المخرج بس).

---

## المتطلبات مرة واحدة

```bash
./Workflows/00-setup.sh
```

السكريبت ده بيتأكد من `ffmpeg`، وبينشئ بيئة بايثون في `~/.venv/content`، وبينزّل `faster-whisper` و`argostranslate`، وبيجرّب كل حاجة.

---

## القوالب

### `01-images-to-video-with-voiceover.sh`
ياخد مجلد صور + ملف صوت، ويطلع فيديو بكل صورة ظاهرة مدة متساوية على طول التعليق الصوتي.

```bash
./Workflows/01-images-to-video-with-voiceover.sh -i project/images -a project/voice.wav -o project/out/ep.mp4
# خيارات: -r 1920x1080  -f 30  --fade
```

### `02-burn-subtitles.sh`
يحرق ملف SRT على الفيديو بخط عربي وستايل مقروء.

```bash
./Workflows/02-burn-subtitles.sh -v project/out/ep.mp4 -s project/out/ep.srt -o project/out/ep_subbed.mp4
# خيارات: --font "Noto Naskh Arabic"  --size 22  --margin 40
```

### `03-transcribe-video.sh`
يفرّغ أي فيديو أو صوت لنص + SRT + VTT باستخدام faster-whisper.

```bash
./Workflows/03-transcribe-video.sh -i project/out/ep.mp4 -o project/out --lang ar --model medium
```

### `04-extract-shorts.sh`
يستخرج مقاطع قصيرة عمودية 1080×1920 من فيديو طويل، إما في أوقات تحددها أو موزعة أوتوماتيك.

```bash
./Workflows/04-extract-shorts.sh -i project/out/ep.mp4 -o project/out/shorts --count 3 --length 45
# أو بأوقات محددة:  --at 00:30,02:10,05:45
```

### `05-tts-narration.sh`
يحوّل نص لتعليق صوتي: Piper للعربي، Kokoro للإنجليزي، espeak كخطة بديلة.

```bash
./Workflows/05-tts-narration.sh -t script.md -o project/voice.wav --engine piper --voice ar
```

### `06-full-episode-pipeline.sh`
الحلقة كاملة من نص السكريبت لفيديو مترجم: TTS ← تفريغ ← ترجمة ← فيديو ← حرق الترجمة.

```bash
./Workflows/06-full-episode-pipeline.sh -s script.md -i project/images -o project/out --lang ar
```

### `07-remove-silence.sh`
يشيل السكتات والوقت الميت.

```bash
./Workflows/07-remove-silence.sh -i raw.mp4 -o clean.mp4 --threshold -35dB --min-silence 0.6
```

### `08-translate-subtitles.sh`
يترجم SRT أوفلاين بـ Argos Translate (عربي ⇄ إنجليزي وأكتر من 40 لغة).

```bash
./Workflows/08-translate-subtitles.sh -i ep.srt -o ep_ar.srt --from en --to ar
```

---

## نصائح تشغيل

- شغّل السكريبتات من جذر المستودع عشان المسارات النسبية تبقى واضحة.
- لو عندك GPU، نزّل نسخة `faster-whisper` بـ CUDA؛ السكريبت بيشتغل على CPU برضه بس أبطأ.
- أي سكريبت بيطبع في الآخر مسار الملف الناتج وحجمه، عشان تتأكد إنه اشتغل فعلًا.
- الأصوات والخطوط: لو الخط العربي مش موجود، السكريبت بيحذّرك ويستخدم الخط الافتراضي.
