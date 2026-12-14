# ✍️ Scripts — الأفكار والبحث وكتابة السكريبت

المرحلة دي بتاخد الموضوع من "فكرة في الدماغ" لـ "سكريبت مكتوب وجاهز يتقرا بصوت عالي".
كل الأدوات هنا بتشتغل أوفلاين على جهازك، مفيش اشتراك ومفيش مفتاح API.

---

## 1) تشغيل موديل لغوي محلي (أساس كل حاجة)

| الأداة | الترخيص | بتعمل إيه | التثبيت |
| --- | --- | --- | --- |
| [Ollama](https://github.com/ollama/ollama) | MIT | بيشغّل موديلات LLM محليًا بأمر واحد، وبيشتغل كسيرفر على `localhost:11434` | `curl -fsSL https://ollama.com/install.sh \| sh` |
| [llama.cpp](https://github.com/ggml-org/llama.cpp) | MIT | نفس الفكرة بس C++ خفيف، بيشتغل على CPU قديم، وبيقرا ملفات GGUF | `git clone https://github.com/ggml-org/llama.cpp && cd llama.cpp && make` |
| [textgen (oobabooga)](https://github.com/oobabooga/textgen) | AGPL-3.0 | واجهة ويب لموديلات محلية مع إعدادات متقدمة | `git clone https://github.com/oobabooga/textgen && cd textgen && ./start_linux.sh` |
| [Open WebUI](https://github.com/open-webui/open-webui) | BSD-3-Clause + شرط براندنج | واجهة دردشة زي ChatGPT لكن على موديلاتك المحلية | `docker run -d -p 3000:8080 --add-host=host.docker.internal:host-gateway -v open-webui:/app/backend/data --name open-webui ghcr.io/open-webui/open-webui:main` |

**موديلات مجانية كويسة للعربي** (بتنزّل من Ollama مباشرة):

```bash
ollama pull qwen2.5:7b        # قوي في العربي، 7B ينفع على 8GB رام
ollama pull llama3.1:8b       # بديل كويس
ollama pull aya:8b            # موديل متعدد اللغات من Cohere، ممتاز في العربي
```

> الموديلات نفسها ليها تراخيص مختلفة (Apache-2.0 / Llama Community License ...). لو الشغل تجاري، شوف صفحة الموديل على Ollama أو Hugging Face.

---

## 2) أدوات سطر أوامر للكتابة والتفكير

| الأداة | الترخيص | بتعمل إيه | التثبيت |
| --- | --- | --- | --- |
| [llm](https://github.com/simonw/llm) | Apache-2.0 | CLI بيتكلم مع أي موديل (محلي أو غيره)، وبيخزن المحادثات في SQLite | `pip install llm && llm install llm-ollama` |
| [Fabric](https://github.com/danielmiessler/Fabric) | MIT | مكتبة "باترنز" جاهزة (تلخيص، استخراج أفكار، كتابة سكريبت، شرح) بأمر واحد | نزّل الـ binary من [Releases](https://github.com/danielmiessler/Fabric/releases) وبعدين `fabric --setup` |
| [vale](https://github.com/vale-cli/vale) | MIT | Linter للأسلوب: بيمسك التكرار، الجمل الطويلة، والمصطلحات الغلط | `snap install vale` أو نزّل binary من Releases |
| [LanguageTool](https://github.com/languagetool-org/languagetool) | LGPL-2.1 | تصحيح إملائي ونحوي أوفلاين لأكتر من 25 لغة | `docker run -d -p 8010:8010 erikvl87/languagetool` |
| [pandoc](https://github.com/jgm/pandoc) | GPL-2.0 | تحويل السكريبت بين Markdown / DOCX / PDF / HTML | `sudo apt install pandoc` |
| [Zotero](https://github.com/zotero/zotero) | AGPL-3.0 | إدارة المصادر والاقتباسات لو المحتوى بحثي | من [zotero.org/download](https://www.zotero.org/download/) |

---

## 3) البحث وجمع المصادر

| الأداة | الترخيص | بتعمل إيه | التثبيت |
| --- | --- | --- | --- |
| [SearXNG](https://github.com/searxng/searxng) | AGPL-3.0 | محرك بحث مجمّع بتشغّله بنفسك، مفيش تتبع ومفيش إعلانات | `docker run -d -p 8080:8080 --name searxng searxng/searxng` |
| [Vane (Perplexica سابقًا)](https://github.com/ItzCrazyKns/Vane) | MIT | محرك إجابات AI فوق SearXNG، بيرجّع مصادر | `git clone https://github.com/ItzCrazyKns/Vane && cd Vane && docker compose up -d` |
| [trafilatura](https://github.com/adbar/trafilatura) | Apache-2.0 | يسحب النص النضيف من أي صفحة ويب (بيسيب الإعلانات والقوائم) | `pip install trafilatura` |
| [newspaper3k](https://github.com/codelucas/newspaper) | MIT | استخراج مقالات وعناوين وميتاداتا | `pip install newspaper3k` |
| [yt-dlp](https://github.com/yt-dlp/yt-dlp) | Unlicense | تنزيل فيديو/صوت من يوتيوب وأكتر من 1000 موقع (للرجوع والمراجعة) | `pip install -U yt-dlp` |

**مثال: تجميع نص 5 مقالات في ملف واحد**

```bash
for u in \
  "https://example.com/article-1" \
  "https://example.com/article-2"; do
  trafilatura -u "$u" >> research/notes.md
  echo -e "\n\n---\n\n" >> research/notes.md
done
```

---

## 4) من البحث لسكريبت: وصفة عملية

```bash
# 1) لخّص المصادر اللي جمعتها بموديل محلي
cat research/notes.md | ollama run qwen2.5:7b \
  "لخص النص ده في 15 نقطة بالعامية المصرية، كل نقطة سطر واحد"

# 2) حوّل النقاط لهيكل سكريبت
cat research/notes.md | ollama run qwen2.5:7b \
  "اكتب سكريبت فيديو 8 دقايق بالعامية المصرية عن الموضوع ده.
   القواعد: مقدمة 30 ثانية تشد المشاهد، 5 أقسام، كل قسم فيه مثال عملي،
   خاتمة فيها سؤال للمشاهدين. ممنوع كلام مكرر. اكتب الأرقام بالحروف."

# 3) راجع الأسلوب (لو vale متثبت)
vale script.md
```

**نصيحة:** خليك دايمًا واعي إن الموديل المحلي ممكن يخترع معلومات. أي رقم أو اسم أو تاريخ في السكريبت لازم يتأكد من المصدر الأصلي قبل التسجيل.

---

## 5) تنظيم المشروع

```
project/
├── research/     # نصوص ومصادر خام
├── script.md     # السكريبت النهائي
├── audio/        # تعليق صوتي (WAV)
├── images/       # صور الحلقة
└── out/          # الفيديو النهائي + الترجمة
```

المرحلة اللي بعدها: [`../Audio`](../Audio/README.md)
