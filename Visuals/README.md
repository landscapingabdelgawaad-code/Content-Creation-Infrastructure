# 🖼️ Visuals — صور ومعالجة مرئيات

توليد صور بالذكاء الاصطناعي، إزالة خلفيات، تكبير الجودة، ومعالجة بالدفعات. كلها محلية ومجانية.

---

## 1) توليد الصور

| الأداة | الترخيص | بتعمل إيه | التثبيت |
| --- | --- | --- | --- |
| [Stable Diffusion WebUI](https://github.com/AUTOMATIC1111/stable-diffusion-webui) | AGPL-3.0 | الواجهة الأشهر لتوليد الصور، فيها كل الإضافات (ControlNet، Inpaint) | `git clone https://github.com/AUTOMATIC1111/stable-diffusion-webui && cd stable-diffusion-webui && ./webui.sh` |
| [ComfyUI](https://github.com/Comfy-Org/ComfyUI) | GPL-3.0 | محرك بالعقد (nodes)، الأقوى للـ pipelines المعقدة والفيديو | `git clone https://github.com/Comfy-Org/ComfyUI && cd ComfyUI && pip install -r requirements.txt && python main.py` |
| [InvokeAI](https://github.com/invoke-ai/InvokeAI) | Apache-2.0 | واجهة منظمة للعمل الاحترافي، ممتازة للـ inpaint والـ layers | `pip install invokeai && invokeai-web` |
| [diffusers](https://github.com/huggingface/diffusers) | Apache-2.0 | مكتبة بايثون لتشغيل موديلات الصور من الكود مباشرة | `pip install diffusers transformers accelerate` |
| [stable-diffusion.cpp](https://github.com/leejet/stable-diffusion.cpp) | MIT | توليد صور بـ C++ على CPU بدون بايثون وبدون GPU | `git clone https://github.com/leejet/stable-diffusion.cpp && cd stable-diffusion.cpp && cmake -B build && cmake --build build --config Release` |

**ملاحظة على الموديلات:** موديلات SD نفسها ليها تراخيص مختلفة (CreativeML OpenRAIL-M وSDXL وغيره)، وبعضها فيه قيود على الاستخدام التجاري أو على محتوى معين. راجع ترخيص الموديل قبل النشر التجاري.

**أقل متطلبات واقعية:** 8GB رام لتوليد 512×512، و16GB+ لو هتشتغل 1024×1024. على CPU بيشتغل بس بطيء (دقايق للصورة).

---

## 2) إزالة الخلفيات

| الأداة | الترخيص | بتعمل إيه | التثبيت |
| --- | --- | --- | --- |
| [rembg](https://github.com/danielgatis/rembg) | MIT | يشيل خلفية أي صورة (أشخاص، منتجات، حيوانات) بأمر واحد | `pip install "rembg[cli]"` |
| [OpenCV](https://github.com/opencv/opencv) | Apache-2.0 | GrabCut وطرق تقليدية لإزالة الخلفية لما rembg يبوظ | `pip install opencv-python` |

```bash
# صورة واحدة
rembg i photo.jpg photo_nobg.png

# مجلد كامل
rembg p images/ images_nobg/

# على دفعات مع خلفية بيضاء بدل الشفافية
rembg i -m u2net photo.jpg photo.png
```

---

## 3) تحسين الجودة والتكبير

| الأداة | الترخيص | بتعمل إيه | التثبيت |
| --- | --- | --- | --- |
| [Real-ESRGAN](https://github.com/xinntao/Real-ESRGAN) | BSD-3-Clause | يكبّر الصور 2x/4x ويرجّع تفاصيل مافيش (للصور القديمة والمضغوطة) | `pip install realesrgan` (أو نزّل الـ binary من Releases) |
| [Pillow](https://github.com/python-pillow/Pillow) | MIT-CMU | أساس معالجة الصور في بايثون: قص، تحجيم، نص، watermarks | `pip install pillow` |
| [ImageMagick](https://github.com/ImageMagick/ImageMagick) | ImageMagick License (شبيه Apache) | تحويل ومعالجة بالدفعات من سطر الأوامر | `sudo apt install imagemagick` |

```bash
# تكبير كل صور مجلد 4x
for f in images/*.png; do
  python3 -m realesrgan.inference_realesrgan -i "$f" -o images_4x --outscale 4
done

# ImageMagick: تحويل دفعة كاملة لـ 1080p جاهزة للفيديو مع خلفية سودة
mogrify -path images_ready -resize 1920x1080 -background black -gravity center -extent 1920x1080 images/*.png
```

---

## 4) أدوات تصميم مفتوحة المصدر (بالماوس)

| الأداة | الترخيص | بتعمل إيه | الموقع |
| --- | --- | --- | --- |
| GIMP | GPL-3.0 | تحرير صور كامل (بديل Photoshop) | <https://www.gimp.org/> |
| Krita | GPL-3.0 | رسم وتلوين رقمي (ومؤخرًا فيه إضافات AI) | <https://krita.org/> |
| Inkscape | GPL-3.0 | تصميم فيكتور و SVG (للّوجو والإنفوجرافيك) | <https://inkscape.org/> |
| Blender | GPL-2.0+ | 3D وموشن جرافيك، وبيشتغل من بايثون (`bpy`) | <https://www.blender.org/> |

---

## 5) وصفة: صور الحلقة جاهزة للفيديو

```bash
# 1) شيل الخلفية
rembg p raw_images/ nobg/

# 2) كبّر الجودة
for f in nobg/*.png; do python3 -m realesrgan.inference_realesrgan -i "$f" -o big/ --outscale 2; done

# 3) وحّد المقاس لـ 1920×1080 بخلفية متدرجة
mogrify -path ready/ -resize 1920x1080 -background '#101820' -gravity center -extent 1920x1080 big/*.png

# 4) اتحقق من المقاسات
identify ready/*.png | head
```

المرحلة اللي بعدها: [`../Video_Automation`](../Video_Automation/README.md)
