"""Redhorde marka görselleri: kullanıcının ana görselinden (marketing/brand/redhorde_key_art.png) simge + açılış üretir.
Kullanım: python3 tools/make_brand.py <proje_kökü>
Üretir: icon.png (1024), assets/icons/icon_192.png, icon_bg_432.png, icon_fg_432.png, icon_mono_432.png,
        marketing/brand/store_icon_512.png (Play Store), assets/splash.png
Simge = görselin yazısız üst kısmı (kan ayı + zombi + sürü; küçük boyda yazı okunmaz). Açılış = görselin tamamı (REDHORDE yazılı).
"""
import sys
from PIL import Image, ImageFilter

root = sys.argv[1]
art = Image.open(f"{root}/marketing/brand/redhorde_key_art.png").convert("RGB")
W, H = art.size
S = int(W * 0.7576)                       # 950/1254: yazının (y≈%77.7) üstünde kalan kare
x0 = W - S - int(W * 0.032)
crop = art.crop((x0, int(H * 0.006), x0 + S, int(H * 0.006) + S))

crop.resize((1024, 1024), Image.LANCZOS).save(f"{root}/icon.png")
crop.resize((512, 512), Image.LANCZOS).save(f"{root}/marketing/brand/store_icon_512.png")
crop.resize((192, 192), Image.LANCZOS).save(f"{root}/assets/icons/icon_192.png")

# Adaptive (Android 8+): arka plan siyah + görsel ortada (görünen alan ~288/432; yuvarlak maskede ağız/göz içeride kalsın)
A, inner = 432, 330
bg = Image.new("RGB", (A, A), (2, 0, 0))
bg.paste(crop.resize((inner, inner), Image.LANCZOS), ((A - inner) // 2, (A - inner) // 2))
bg.save(f"{root}/assets/icons/icon_bg_432.png")
Image.new("RGBA", (A, A), (0, 0, 0, 0)).save(f"{root}/assets/icons/icon_fg_432.png")
# Tek renk (Android 13 temalı simge): koyu zombi + sürü silüeti beyaz
small = crop.resize((inner, inner), Image.LANCZOS)
r, g, b = small.split()
sil = r.point(lambda v: 255 if v < 110 else 0).filter(ImageFilter.MedianFilter(5))
mono = Image.new("RGBA", (A, A), (255, 255, 255, 0))
alpha = Image.new("L", (A, A), 0)
alpha.paste(sil, ((A - inner) // 2, (A - inner) // 2))
mono.putalpha(alpha)
mono.save(f"{root}/assets/icons/icon_mono_432.png")

# Açılış: görselin tamamı (siyah zemin; project.godot boot_splash/bg_color ile aynı)
art.resize((1080, 1080), Image.LANCZOS).save(f"{root}/assets/splash.png")
print("ok")
