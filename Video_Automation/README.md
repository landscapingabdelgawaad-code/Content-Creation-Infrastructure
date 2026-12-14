# 🎞️ Video_Automation — مونتاج برمجي وترجمة وإنتاج

المجلد ده هو اللي بيحوّل الصور والصوت لملف MP4 جاهز للنشر، وبيضيف الترجمة، ويطلع الـ Shorts.

---

## 1) المونتاج البرمجي

| الأداة | الترخيص | بتعمل إيه | التثبيت |
| --- | --- | --- | --- |
| [FFmpeg](https://ffmpeg.org/) | LGPL-2.1+ | الأداة الأم: قص، دمج، فلاتر، ترجمة، تسريع، تسجيل شاشة، كل حاجة | `sudo apt install ffmpeg` |
| [MoviePy](https://github.com/Zulko/moviepy) | MIT | مونتاج من بايثون (كليب، نص، انتقالات، صوت) بكود قصير | `pip install moviepy` |
| [ffmpeg-python](https://github.com/kkroening/ffmpeg-python) | Apache-2.0 | بناء أوامر FFmpeg معقدة من بايثون بشكل مقروء | `pip install ffmpeg-python` |
| [PyAV](https://github.com/PyAV-Org/PyAV) | BSD-3-Clause | قراءة وكتابة فريمات فيديو من بايثون (تحكم دقيق) | `pip install av` |
| [auto-editor](https://github.com/WyattBlue/auto-editor) | Unlicense | يشيل السكتات والصمت أوتوماتيك ويطلّع فيديو أسرع | `pip install auto-editor` |
| [Kdenlive](https://github.com/KDE/kdenlive) | GPL-3.0 | مونتاج بالماوس (لما تحتاج تشوف بعينك) | `sudo apt install kdenlive` |
| [MLT](https://github.com/mltframework/mlt) | LGPL-2.1 | المحرك اللي شغّال ورا Kdenlive، ينفع تستخدمه من سكريبت | `sudo apt install libmlt-dev` |
| [OpenTimelineIO](https://github.com/AcademySoftwareFoundation/OpenTimelineIO) | Apache-2.0 | صيغة تبادل تايم لاين بين البرامج (EDL/XML) | `pip install opentimelineio` |
| [VidGear](https://github.com/abhiTronix/vidgear) | Apache-2.0 | معالجة فيديو سريعة (streams، multi-threaded) | `pip install vidgear` |
| [Remotion](https://github.com/remotion-dev/remotion) | Remotion License ⚠️ | فيديو بالكود بـ React (متحرك، نصوص، رسوم) | `npm i remotion` |

> ⚠️ **Remotion**: مجاني للأفراد والشركات لحد 3 موظفين، وأي شركة أكبر لازم ترخيص مدفوع. عشان كده هو **اختياري** ومش داخل في أي Pipeline في المستودع ده. لو عايز بديل حر 100%: FFmpeg + MoviePy + Blender.

---

## 2) الترجمة والـ subtitles

| الأداة | الترخيص | بتعمل إيه | التثبيت |
| --- | --- | --- | --- |
| [auto-subtitle](https://github.com/m1guelpf/auto-subtitle) | MIT | يأخد فيديو، يفرّغه بـ Whisper، ويحرق الترجمة في خطوة | `git clone https://github.com/m1guelpf/auto-subtitle && pip install -r auto-subtitle/requirements.txt` |
| [faster-whisper](https://github.com/SYSTRAN/faster-whisper) | MIT | التفريغ الأساسي (شوف مجلد Audio) | `pip install faster-whisper` |
| [aeneas](https://github.com/readbeyond/aeneas) | AGPL-3.0 | مزامنة نص مكتوب مع صوت (forced alignment) لتوقيت دقيق | `pip install aeneas` |
| [Subtitle Edit](https://github.com/SubtitleEdit/subtitleedit) | MIT | محرر ترجمة قوي (GUI + CLI) لتنضيف التوقيتات | من [Releases](https://github.com/SubtitleEdit/subtitleedit/releases) |
| [Argos Translate](https://github.com/argosopentech/argos-translate) | MIT | ترجمة أوفلاين بالكامل، موديلات بتنزّل مرة واحدة | `pip install argostranslate` |
| [LibreTranslate](https://github.com/LibreTranslate/LibreTranslate) | AGPL-3.0 | نفس الفكرة كسيرفر API محلي (ينفع لأدوات تانية) | `docker run -d -p 5000:5000 libretranslate/libretranslate` |

### ترجمة أوفلاين بـ Argos

```bash
# مرة واحدة: نزّل موديل عربي ⇄ إنجليزي
argos-translate-cli --update-languages
python3 -c "import argostranslate.package as p; p.update_package_index(); \
av=p.get_available_packages(); \
pkg=[x for x in av if x.from_code=='en' and x.to_code=='ar'][0]; \
print(p.install_from_path(pkg.download()))"
```

بعد كده استخدم القالب: [`../Workflows/08-translate-subtitles.sh`](../Workflows/08-translate-subtitles.sh)

---

## 3) وصفات FFmpeg اللي بنستخدمها كل يوم

```bash
# 1) حرق ترجمة بخط عربي واضح
ffmpeg -i in.mp4 -vf "subtitles=subs.srt:force_style='FontName=Noto Naskh Arabic,FontSize=22,PrimaryColour=&H00FFFFFF,OutlineColour=&H00000000,BorderStyle=1,Outline=2,Shadow=0'" \
  -c:a copy out.mp4

# 2) تحويل فيديو أفقي لعمودي 9:16 بخلفية ضبابية (شكل احترافي للـ shorts)
ffmpeg -i in.mp4 -filter_complex \
  "[0:v]scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920,gblur=sigma=25[bg]; \
   [0:v]scale=1080:-2[fg]; \
   [bg][fg]overlay=(W-w)/2:(H-h)/2" \
  -c:v libx264 -crf 20 -c:a aac shorts.mp4

# 3) دمج 3 فيديوهات ورا بعض
printf "file '%s'\n" a.mp4 b.mp4 c.mp4 > list.txt
ffmpeg -f concat -safe 0 -i list.txt -c copy joined.mp4

# 4) انتقال ناعم بين مقطعين (crossfade 1 ثانية)
ffmpeg -i a.mp4 -i b.mp4 -filter_complex \
  "[0][1]xfade=transition=fade:duration=1:offset=4[v]" -map "[v]" out.mp4

# 5) استخراج الصوت بس
ffmpeg -i in.mp4 -vn -ac 1 -ar 16000 audio.wav

# 6) ضغط فيديو للنشر (حجم أصغر، جودة كويسة)
ffmpeg -i in.mp4 -c:v libx264 -preset slow -crf 23 -c:a aac -b:a 128k -movflags +faststart out.mp4
```

---

## 4) MoviePy: مونتاج من بايثون

```python
from moviepy import ImageClip, AudioFileClip, concatenate_videoclips

audio = AudioFileClip("voice.wav")
per_image = audio.duration / 5

clips = [
    ImageClip(f"images/{i}.png").with_duration(per_image).resized(height=1080)
    for i in range(1, 6)
]
video = concatenate_videoclips(clips, method="compose").with_audio(audio)
video.write_videofile("out.mp4", fps=30, codec="libx264", audio_codec="aac")
```

> MoviePy 2.x غيّر أسماء الدوال (`set_duration` بقت `with_duration`). لو عندك كود قديم شغّال على 1.x، ثبّت الإصدار: `pip install "moviepy<2"`.

---

## 5) الفلو الكامل للإنتاج

```
images/ + voice.wav
        │
        ├─► 01-images-to-video-with-voiceover.sh   →  episode.mp4
        │
        ├─► 03-transcribe-video.sh                 →  episode.srt
        │           │
        │           └─► 08-translate-subtitles.sh  →  episode_ar.srt
        │                       │
        │                       └─► 02-burn-subtitles.sh → episode_subbed.mp4
        │
        └─► 04-extract-shorts.sh                   →  shorts/short_01.mp4 ...
```

كل الأوامر دي موجودة جاهزة في [`../Workflows`](../Workflows/README.md).
