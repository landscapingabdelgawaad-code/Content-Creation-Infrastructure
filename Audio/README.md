# 🔊 Audio — صوت: TTS، تحسين، وتفريغ

المجلد ده فيه 3 حاجات مختلفة: تحويل النص لصوت، تنضيف وتحسين الصوت، وتحويل الصوت لنص.
كلها أوفلاين، ومجانية، وبتشتغل على CPU (الـ GPU أسرع بس مش شرط).

---

## 1) تحويل النص لصوت (TTS)

| الأداة | الترخيص | بتعمل إيه | التثبيت |
| --- | --- | --- | --- |
| [Piper](https://github.com/OHF-Voice/piper1-gpl) | GPL-3.0 | أسرع TTS محلي، بيشتغل realtime على Raspberry Pi، وفيه أصوات عربية | `pip install piper-tts` |
| [Kokoro](https://github.com/hexgrad/kokoro) | Apache-2.0 | موديل صغير (82M) بجودة عالية جدًا للإنجليزي | `pip install kokoro soundfile` |
| [Coqui TTS](https://github.com/coqui-ai/TTS) | MPL-2.0 | مجموعة كبيرة من الموديلات، وفيه XTTS لاستنساخ الصوت | `pip install TTS` |
| [F5-TTS](https://github.com/SWivid/F5-TTS) | MIT | استنساخ صوت من عيّنة قصيرة، جودة عالية | `pip install f5-tts` |
| [eSpeak NG](https://github.com/espeak-ng/espeak-ng) | GPL-3.0 | صوت روبوتي بسيط جدًا، خفيف، وبيشتغل في أي مكان كخطة بديلة | `sudo apt install espeak-ng` |

### Piper بالعربي (الأسهل والأسرع)

```bash
mkdir -p ~/voices && cd ~/voices
# صوت عربي أردني (كفاية للفصحى، وبيقرا العامية مع تحريف بسيط)
curl -LO https://huggingface.co/rhasspy/piper-voices/resolve/main/ar/ar_JO/kareem/medium/ar_JO-kareem-medium.onnx
curl -LO https://huggingface.co/rhasspy/piper-voices/resolve/main/ar/ar_JO/kareem/medium/ar_JO-kareem-medium.onnx.json

echo "أهلا بيك في الحلقة الجديدة" | piper --model ar_JO-kareem-medium.onnx --output_file out.wav
```

أصوات تانية (إنجليزي، ألماني، إسباني ...): <https://rhasspy.github.io/piper-samples/>

### Kokoro للإنجليزي

```bash
python3 - <<'PY'
from kokoro import KPipeline
import soundfile as sf
pipe = KPipeline(lang_code='a')          # a = American English
audio = [a for _,_,a in pipe("Welcome back to the channel.", voice="af_heart")]
import numpy as np
sf.write("out.wav", np.concatenate(audio), 24000)
PY
```

> Kokoro مش بيقرا عربي. للعربي استخدم Piper أو Coqui XTTS.

### نصيحة جودة
- اكتب النص من غير رموز ولا إيموجي، وحوّل الأرقام لحروف ("2026" ← "ألفين وستة وعشرين").
- قسّم النص لجمل قصيرة، وخلي كل جملة في سطر.
- اطلع الصوت 48kHz أو 44.1kHz WAV، وبعدها ظبط المنسوب (تحت).

---

## 2) تحسين وتنضيف الصوت

| الأداة | الترخيص | بتعمل إيه | التثبيت |
| --- | --- | --- | --- |
| [DeepFilterNet](https://github.com/Rikorose/DeepFilterNet) | MIT / Apache-2.0 (مزدوج) | إزالة ضوضاء وصدى من التسجيل، أفضل نتيجة على صوت الكلام | `pip install deepfilternet` |
| [RNNoise](https://github.com/xiph/rnnoise) | BSD-3-Clause | إزالة ضوضاء خفيفة realtime | `git clone https://github.com/xiph/rnnoise && cd rnnoise && ./autogen.sh && ./configure && make` |
| [Demucs](https://github.com/facebookresearch/demucs) | MIT | فصل الصوت عن الموسيقى (vocal / drums / bass / other) | `pip install demucs` |
| [SoX](https://sox.sourceforge.net/) | GPL-2.0 | مقص وأدوات صوت سطر أوامر (trim، norm، silence، resample) | `sudo apt install sox` |
| [pydub](https://github.com/jiaaro/pydub) | MIT | تعديل صوت من بايثون (قص، دمج، تغيير سرعة) | `pip install pydub` |
| [librosa](https://github.com/librosa/librosa) | ISC | تحليل صوت (waveform، tempo، pitch) للأبحاث والتزامن | `pip install librosa` |
| [FFmpeg](https://ffmpeg.org/) | LGPL-2.1+ | كل فلاتر الصوت (loudnorm، afftdn، silenceremove) | `sudo apt install ffmpeg` |

### وصفات FFmpeg جاهزة

```bash
# 1) ظبط المنسوب لمعيار النشر (-14 LUFS زي يوتيوب) في مرور واحد
ffmpeg -i voice.wav -af loudnorm=I=-14:TP=-1.5:LRA=11 -ar 48000 voice_norm.wav

# 2) إزالة ضوضاء الخلفية
ffmpeg -i voice.wav -af afftdn=nf=-25 voice_clean.wav

# 3) شيل السكتات الطويلة (أكتر من 0.6 ثانية)
ffmpeg -i voice.wav -af silenceremove=stop_periods=-1:stop_duration=0.6:stop_threshold=-35dB voice_tight.wav

# 4) تسريع الكلام 10% من غير ما يبقى صوته مضحك (atempo بيحافظ على الطبقة)
ffmpeg -i voice.wav -filter:a "atempo=1.1" voice_fast.wav
```

### مثال: صوت نضيف من تسجيل موبايل

```bash
deepFilter voice_raw.wav --output-dir cleaned/ \
  && ffmpeg -i cleaned/voice_raw.wav -af loudnorm=I=-14:TP=-1.5:LRA=11 -ar 48000 final.wav
```

---

## 3) تفريغ الصوت لنص (Speech to Text)

| الأداة | الترخيص | بتعمل إيه | التثبيت |
| --- | --- | --- | --- |
| [faster-whisper](https://github.com/SYSTRAN/faster-whisper) | MIT | أسرع تنفيذ لـ Whisper (4x أسرع، ذاكرة أقل)، الأفضل للاستخدام اليومي | `pip install faster-whisper` |
| [Whisper](https://github.com/openai/whisper) | MIT | الموديل الأصلي من OpenAI، مرجعي ودقيق | `pip install -U openai-whisper` |
| [whisper.cpp](https://github.com/ggml-org/whisper.cpp) | MIT | Whisper بـ C++، بيشتغل على CPU ضعيف بدون بايثون | `git clone https://github.com/ggml-org/whisper.cpp && cd whisper.cpp && make` |
| [WhisperX](https://github.com/m-bain/whisperX) | BSD-2-Clause | توقيت على مستوى الكلمة + تحديد المتكلم (diarization) | `pip install whisperx` |
| [stable-ts](https://github.com/jianfch/stable-ts) | MIT | توقيتات أدق ومستقرة، بيرجّع كلمات مسنودة بدل تقديرات | `pip install -U stable-ts` |
| [whisper-timestamped](https://github.com/linto-ai/whisper-timestamped) | AGPL-3.0 | توقيت كلمة بكلمة مع احتمالات | `pip install whisper-timestamped` |
| [Vosk](https://github.com/alphacep/vosk-api) | Apache-2.0 | تعرف صوت خفيف أوفلاين، مناسب للـ realtime والموبايل | `pip install vosk` |

### تفريغ سريع بأحسن إعدادات للعربي

```bash
ffmpeg -i input.mp4 -vn -ac 1 -ar 16000 audio.wav

python3 - <<'PY'
from faster_whisper import WhisperModel
model = WhisperModel("large-v3", device="cpu", compute_type="int8")   # على GPU: device="cuda", compute_type="float16"
segments, info = model.transcribe("audio.wav", language="ar", vad_filter=True,
                                  initial_prompt="المتحدث بيتكلم بالعامية المصرية عن المحتوى والتصوير.")
for s in segments:
    print(f"[{s.start:6.2f} → {s.end:6.2f}] {s.text.strip()}")
PY
```

**اختيار حجم الموديل:** `tiny` أسرع وأقل دقة، `small` توازن كويس، `medium` دقيق، `large-v3` الأدق وبطيء على CPU.

**خدعة مهمة:** `initial_prompt` بيحسّن النتيجة جدًا. حط فيه أسماء العلم والمصطلحات اللي هتتكرر (اسم القناة، أسماء المنتجات، كلمات إنجليزية).

### توقيت على مستوى الكلمة (للـ captions المتحركة)

```bash
whisperx audio.wav --model large-v3 --language ar --align_model "jonatasgrosman/wav2vec2-large-xlsr-53-arabic" --output_format srt
```

---

## Pipeline الصوت الكامل

```
سكريبت.md  →  Piper (TTS)  →  voice.wav  →  loudnorm  →  audio.wav
                                                    ↓
                              faster-whisper  →  subtitles.srt
```

القوالب الجاهزة: [`../Workflows/05-tts-narration.sh`](../Workflows/05-tts-narration.sh) و [`../Workflows/03-transcribe-video.sh`](../Workflows/03-transcribe-video.sh)
