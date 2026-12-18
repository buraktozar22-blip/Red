# Claude için proje kuralları

## Deneme linki — HER ZAMAN
- Kullanıcı her aşamadan / her değişiklikten sonra oyunu deneyebileceği linki ister. Bunu asla unutma.
- Her push'tan sonra `.github/workflows/web-build.yml` çalışır, oyunu Web'e export edip `gh-pages` dalına yayınlar.
- Push sonrası Actions çalışmasının başarılı bittiğini kontrol et (`gh api repos/buraktozar22-blip/Red/actions/runs?per_page=1`),
  başarısızsa logdaki hatayı düzelt, sonra yanıtının sonunda linki ver:
  **https://buraktozar22-blip.github.io/Red/**  (APK: https://buraktozar22-blip.github.io/Red/redhorde.apk)
- Web export tek iş parçacıklı (thread_support=false) yapılır; GitHub Pages COOP/COEP başlığı vermediği için gerekli.

## Proje
- Oyunun adı: **Redhorde: Zombie Arena** (logoda tek kelime REDHORDE; repo/link adı Vlys olarak kaldı). Paket: com.redhorde.zombiearena.
  (Ad geçmişi: "Deadwave" Play/Steam'deki zombi oyunlarıyla, "Rotwave" itch.io'daki bir oyunla çakıştı -> 2026-12 Redhorde.
  Marka görseli kullanıcının: marketing/brand/redhorde_key_art.png; simge/açılış tools/make_brand.py ile üretilir
  (simge = görselin yazısız üst kısmı, açılış = tamamı). Play Store simgesi marketing/brand/store_icon_512.png.
  Test imza anahtarının iç adları "deadwave" kaldı.)
- Godot 4.5+, GDScript, Android hedefli 2D arena roguelite. Mimari için README.md'ye bak.
- Kullanıcı Türkçe konuşuyor; yanıtlar Türkçe.
- Aşama aşama ilerlenir; her aşamanın sonunda kullanıcının onayı beklenir.
- Depo: buraktozar22-blip/Red (2026-12-18 taşındı; önceki buraktozar5/Vlys ve glorks111/vlys hesapları GitHub tarafından askıya alındı).
  Deneme linki ve APK yeni adreste. APK test imza anahtarı yeni Actions önbelleğinde yeniden üretildi (eski APK kaldırılıp yenisi kurulmalı).
- Geliştirme dalı: oturumun verdiği dal (web-build gh-pages dışındaki her dalda çalışır).
- Denge botu (balance.yml) yalnızca elle başlatılır; her push'ta çalıştırma.

## Kullanıcının kalıcı istekleri (UNUTMA)
- Tema: ZOMBİ KIYAMETİ. Tasarım dokümanı: docs/TASARIM.md (onaylı kararlar orada).
- Karakterler: 10 hayatta kalan (Kasap, Mühendis, Eski Asker, Kurye, Sahra Doktoru + Polis, Kimyager, Tarikatçı, Çiftçi, Kaykaycı).
  Ekran boyutuna göre büyüklük (dik ekranda devleşmemeli).
- Düşmanlar zombi türleri (koşan, sürünen, kokuşmuş, asit tüküren, zırhlı, patlayan şişko, dev zombi).
- Arena: koyu asfalt (#1e2024-#26292e), çatlak/şerit/moloz/leke, paslı barikat + beton blok + dikenli tel sınır.
- Joystick ekranın her yerinde, dokunulan yerde belirir.
- Run 20 dalga, sonra SORU SORMADAN Sonsuz Mod (Megabonk tarzı: "HAYATTA KAL!" yazısı, run ölünce biter, skor sıralamaya girer).
  Her dalgada oyun bir tık zorlaşır (wave_config.tres).
- Silah sayısı fazla olmalı (yakın + ateşli), 4 tier, birleştirme.
- Her dalga sonunda: özellik (stat) seçimi + mağaza (silah/eşya). Run başında başlangıç silahı seçimi.
- Bitti: Tehlike 0-5, Başarımlar/kilitler (test: Başarımlar ekranında 'tüm kilitleri aç'), Boss'lar, yeni ana menü + ayarlar.
- 'Hepsini yap' paketi BİTTİ: öfke/ulti + dash + kombo + kritik; ikmal paraşütü, yaralı NPC, işaret fişeği, lanetli dalga,
  kan ayı, varil/araba/kanalizasyon/elektrik kesintisi, haritalar (şehir/hastane/AVM/orman/otoyol); sinerjiler, efsanevi/lanetli
  eşyalar, Tier IV gücü; yeni zombiler (çığlıkçı, kalkanlı polis, kazıcı, sülük, hayalet, köpek); yeni karakterler (Polis,
  Kimyager, Tarikatçı, Çiftçi, Kaykaycı → toplam 10); günlük meydan okuma, zombi kod defteri, Sığınak (elmas).
- Bitti: kademeli dalga süreleri (30/40/50/60/75, sonsuz 60), görsel kalite (gradyan gölge, detaylı objeler, zemin dokusu),
  ses/müzik (tools/gen_audio.py ile sentez; Sfx kayıt defteri, GameAudio olay yönetmeni, hitstop, titreşim).
- Bitti: ilk 60 saniye eğitimi (src/ui/tutorial; ilk OYNA basışında, Ayarlar > Eğitim > OYNA ile tekrar; test: --tutorial).
- Bitti: performans (SpriteBaker atlası: zombi/kristal/zemin detayı tek dokuda; Grafik Otomatik/Yüksek/Düşük,
  FPS göstergesi; Web ölçüm: ?play&test-wave=8&perf&fps). CI release APK üretir (gradle'sız; test imza anahtarı Actions önbelleğinde, repoda değil; simge+açılış: tools/make_brand.py -> icon.png, assets/icons, assets/splash.png).
- Bitti: yeni boss sistemi (4 İtfaiyeci, 8 Asit Kusan, 12 Kasap Şefi, 16 Nekro-Parazit, 20 Kıyamet Lordu; sonsuzda 25/30/35... mutantlar,
  her 4.'sü ikili). Boss dalgası 2 aşamalı: önce normal süre + normal zombiler, süre bitince boss gelir ve sayaç durur;
  4/8'de boss aşamasında çok az zombi, diğerlerinde normal oran. Boss ölünce 2 sn kutlama + Boss Sandığı.
  Dinamik boss canı (WaveConfig.boss_hp, docs/TASARIM.md). Zombilerin içinden geçilir (gövde engeli kapalı, kullanıcı isteği);
  hafif tutunma yavaşlatması + zombi atılması var. Test: --boss-now (boss hemen), --weak-bosses.
- Bitti: Sonsuz Mod paketi — sıralama (src/meta/leaderboard.gd, ana menü SIRALAMA; Dünya sekmesi Supabase (proje cpckucyhihnptjchnokx, tablo scores, sütun hero; publishable anahtar cfg içinde; test/headless run gönderilmez):
  docs/SIRALAMA.md, data/online/leaderboard.cfg), sonsuz zombi zorlaşması + birikmeli sonsuz lanetler (src/wave/endless_curse.gd),
  sonsuz boss'lar: Kovan Titanı / Gölge İkizler / Çürümüş Tank + görünür mutasyonlar + boss canı zombilerle aynı büyür + turda büyüme.
  Siyah ekran düzeltmesi: SpriteBaker sıfırlama zinciri (en az 2 sn arayla). Test: --ui-auto (arayüzü gerçekten tıklar, takılırsa yazar).
  Karakter kilitleri: en iyi dalga + öldürme her dalga sonunda kaydedilir (RunState.bank_progress), açılınca duyuru.
  İlk açılışta takma ad penceresi (src/ui/main_menu/nick_dialog.gd; test: --nick). Otomatik grafik oyun içinde çözünürlük değiştirmez.
- Bitti: tekrar oynanabilirlik paketi (docs/TASARIM.md "Tekrar oynanabilirlik"): Haftalık Meydan Okuma (src/meta/weekly.gd, 12 kural,
  haftalık sıralama; Supabase'e week sütunu: docs/SIRALAMA.md; test: --weekly --weekly-index=N), sonsuz uyum (src/wave/adaptation.gd)
  + azalan getiri (Player.soft_cap), günlük görevler (src/meta/quests.gd), silah evrimleri (src/weapons/evolution.gd, 25 gizli tarif;
  test: --evo-test). Temas hasarı Brotato tarzı (grup art arda vurur), taban can 15.
- Bitti: silah slotları (src/ui/shop/weapon_slots.gd): mağaza / Boss Sandığı / duraklatmada silaha dokun -> tüm özellikler;
  sandıkta slot doluysa sat/birleştir veya "X YERİNE AL" (seçili silah satılır, boss silahı alınır). Test: --chest-screen --full-slots, --pause-screen, --select-slot.
- Reklam Aşama 1 BİTTİ (TEST REKLAMI, src/autoload/ads.gd; sıklık sabitleri dosyanın başında): zorunlu geçiş reklamı run sonu (1 dk arayla)
  + dalga arası mağaza öncesi HER 4 DALGADA BİR (4, 8, 12, 16, 20), Sonsuz Mod'da HER 3 DALGADA BİR (23, 26...; ENDLESS_EVERY_WAVES);
  reklam o an yüklenmemişse sonraki mağazaya ertelenir, 50 dk'dan eski yüklü reklam yenilenir; ilk run ısınması KALDIRILDI (kullanıcı isteği: ilk run'da da 4. dalgadan itibaren); eğitim run'ı da reklamı engellemez (eskiden RunState.tutorial tüm ilk run'ı reklamsız yapıyordu); banner yalnızca ana menü; ödüllü: canlanma (run başına 1, her modda, %50 can),
  run sonu elmas x2, mağaza bedava yenileme (dalga başına 1), boss sandığı yeni teklif, günlük hediye (3x5 elmas). Reklamsız: meta["ad_free"].
  Testlerde kapalı; --ads ile açılır (--ads-accept, --ads-autoclose, --ads-now, --die-now).
- Reklam Aşama 2 (gerçek AdMob) KURULDU: src/ads/admob_native.gd (Poing AdMob v5.1.0 Android tekillerine doğrudan bağlanır,
  UMP izin formu, geçiş + ödüllü önyükleme). Kimlikler data/ads/admob.cfg (app ~5030324491, geçiş /3384528347, ödüllü /4993123482);
  test_mode=true iken Google test birimleri. CI: web export'tan SONRA eklenti indirilir, Gradle derlemesi (android_source.zip elle açılır,
  compress_native_libraries=true; APK ~59 MB, 100 MB sınırı kontrolü). Banner yalnızca web test ekranında (gerçek banner yok).
- Denge düzeltmesi (oyuncu: 'çok kolay'): malzeme azaldı + yenileme pahalılaştı, ilk boss sandığı Tier II, ulti dalgayla yavaş dolar,
  boss canı oyuncunun ölçülen gerçek hasarına göre (WaveManager.measured_dps, boss_measured_share), Yönetmen +%120.
- Reklamları Kaldır satın alması (src/ads/play_billing.gd, resmi Godot Google Play Billing v3.3.0 eklentisi CI'da indirilir):
  Play Console ürün kimliği `remove_ads` (tek seferlik). Alınınca meta["ad_free"] (zorunlu reklam/banner yok, ödüllü bonuslar
  reklamsız verilir). Ayarlar > Reklamsız + ana menü REKLAMSIZ butonu (fiyat Play'den gelince); GERİ YÜKLE. Test: --iap-test.
  Satın alma yalnızca Play'den kurulan sürümde çalışır (dahili test kanalı).
- Sonsuz Mod boss'larında boss aşamasında tek tük zombi (WaveConfig.is_easy_boss_wave).
- Performans 2 (geç dalga FPS): zombi ayrışması düz dizi + komşu sınırı + yarı kare güncelleme (250 zombide fizik ~40 ms -> ~12 ms,
  WaveManager._physics_process); zombi atlas hücresi boyu %6 kademeli (ZombieVisual.quant_radius) -> sonsuzda atlas sıfırlaması yok.
- Boss sandığı ekranı içerik görünmeme koruması: SafeAreaMargin mantıksız güvenli alanı sınırlar/odakta yeniden ölçer,
  BossChestScreen._fit (ekrana sığdır) + _watchdog (başlık ekranda değilse yeniden kur).
- Bitti: 15 meslek (imza) silahı (WeaponDB.SIGNATURE, sahibine +%20, mağazada meslek ağırlığı; test: --weapons=aile:tier,...),
  13 karakter (Madenci, Avcı, Boksör eklendi; zorlaşan kilit merdiveni + elmasla açma), Elmas Marketi (Sığınak ekranı: geliştirmeler /
  karakterler / takviyeler; test: --shelter-test --market-tab=N), canlanmada 3 sn dokunulmazlık, boss canı tavanı (docs/TASARIM.md sonu).
- Bitti: Sezonlu sıralama (aylık, src/meta/season.gd; ay sonu ödül penceresi src/ui/main_menu/season_dialog.gd, rozetler;
  test: --season-reward=SIRA:TOPLAM) + ülke sıralaması ("Ülkem" sekmesi, country sütunu: docs/SIRALAMA.md; test: --rank-tab=season|country).
  Sıralamada "Dünyada / bu sezon / ülkende #N" gösterilir. Mağazadaki "Kilitle" butonu kaldırıldı (kullanıcı isteği).
- Bitti: para paketi — Sezon Bileti (src/meta/season_pass.gd, ekran season_pass_screen; ana menü BİLET), Başlangıç Paketi,
  elmas paketleri, Reklamsız +300 elmas (src/meta/products.gd; PlayBilling çok ürünlü + consumePurchase), kıyafetler
  (src/meta/cosmetics.gd; Market > KIYAFETLER / MAĞAZA). Play Console ürün kimlikleri: docs/SATIN_ALMA.md.
  Test: --iap-test --iap-auto=ID, --pass-xp=N --pass-premium --pass-test, --skin=ID, --all-skins, --starter-offer.
- Kullanıcı edinme reklamları (docs/REKLAM_KAMPANYASI.md): oynanabilir reklam marketing/playable/index.html (tek dosya HTML5,
  CI -> /playable/, redhorde_playable_google.zip (ExitApi), redhorde_playable_mraid.html; tools/build_playable.py),
  video reklamlar TR/EN 15/30 sn 9:16-16:9-1:1 (scratchpad vid/ad.py + adplan.py; repoda değil, kullanıcıya dosya olarak verildi).
- data/ads/admob.cfg test_mode=true (TEST reklamları): kullanıcının henüz AdMob/Play hesabı YOK (2026-12-18). Hesap açılınca kendi kimlikleri + test_mode=false.
- Bitti: Tehlike 1-8 (6 Mutasyon: mor auralı mutant zombi; 7 Kuşatma: iki yönden sürü + hızlı boss; 8 Son Gün: iyileşme -%35 +
  zehirli gölet; src/data_types/danger/*_mod.gd). Tüm kademeler yeniden ayarlandı + güç dengesi rampası (WaveConfig.danger_scaled:
  1. dalgada etkinin %55'i, 8. dalgada tamamı). Test: --danger=8. Ana menü sol altta her zaman REKLAMLARI KALDIR butonu
  (satın alma yoksa "yalnızca Play sürümü" uyarısı).
- Performans 3 (kullanıcı: A34'te FPS düşüyor): asfalt zemin shader'ı artık DecalBake SubViewport'una bir kez çizilir
  (eskiden her karede her pikselde ~50 gürültü); zombilerin fizik şekli kapalı, mermi isabeti WaveManager.hit_grid ızgarasıyla
  (Projectile._check_enemies); MapProp.resolve düz dizilerle; mobilde Engine.max_fps=60 + max_physics_steps_per_frame=2;
  otomatik grafik düşürmesi kaydedilir (sonraki açılışta düşük başlar). FPS göstergesi sağ üstte, duraklat tuşunun solunda.
- SIRADAKİ: release imzası/AAB + Google Play. Kullanıcı Play Console hesabını açınca haber verecek; ÖNCE 'başlayalım mı?' diye sor.
- Bitti (Aralık 2026): oyun YALNIZCA DİKEY + tek elle (kullanıcı isteği: oyuncuların ~%80'i tek elle oynuyor). project.godot 720x1280,
  orientation=1; yatay pencerede (masaüstü web) SceneRouter içerik oranını KEEP yapar -> ortada 9:16 şerit. Kamera kısa kenarda 680,
  uzun kenarda 1210 dünya pikseli gösterir. HUD: can/XP sol üst, dalga/süre sağ üst, FPS duraklatın altında, ULTI/DASH sağ alt.
  Tüm ekranlar dikey düzende (kartlar 2 sütun, alt çubukta Geri/İleri başparmak bölgesinde). CI ekran görüntüleri 720x1560
  (+ landscape.png / menu_landscape.png yatay kontrol). KALAN (onay bekliyor): 4) oynanabilir reklam + tanıtım videoları dikey oynanışla.
- Bitti (Aralık 2026): yeni görsel arayüz (kullanıcı onaylı taslaklar, scratchpad mock/m.html): 40 silah çizimi SVG -> PNG
  (tools/weapon_art: art.js + extra.js silahlar, icons.js arayüz/özellik ikonları; `node tools/weapon_art/gen.js` ->
  assets/weapons/ui|hand, assets/ui/icons, src/weapons/weapon_art_data.gd tutma noktaları; elde silah Weapon._draw çizimi kullanır,
  hand/*.import mipmap'li). UiKit metal stil (btn_style 3B buton, add_shine, glow kartlar, icon/icon_label/badge/weapon_rows).
  Özellik seçimi tam genişlik kartlar (ikon + "Mevcut: a → b"), mağaza kartları (resim alanı + simgeli satırlar + malzeme fiyat),
  başlangıç silahı vitrini + 3 sütun ızgara (test: --weapon-step), HUD (portre + seviye rozeti, bölmeli can, dalga hapı, ULTİ/KAÇ
  halkalı simgeli), ana menü (profil çubuğu, yan rozetler, haftalık şerit, portreli OYNA, alt sekme çubuğu).
- HATIRLAT: hesap açılınca ve para kazanmaya başlayınca docs/YAYIN_VE_VERGI.md listesini (W-8BEN, 20/B istisnası, ödeme bekletme,
  imza anahtarı yedeği) kullanıcıya madde madde hatırlat. Kullanıcı açıkça istedi.
- Bitti: Sonsuz Perkleri (her 5 dalga) + Sertleşme (mağaza) + boss sonrası kalkan (docs/TASARIM.md "Sonsuz Mod güç artışı").
- Bitti: Savaş Dronu (src/player/companion_drone.gd; Play ürünü `companion_drone`, ₺199, tüketilmez; Market > MAĞAZA kartı; hasar ×1,25 / alınan ×0,80, sonsuzda dalga başına %3,5 büyür, tavan ×4; ~+8..11 dalga). Test: --drone, --iap-test --iap-auto=companion_drone.
- Bitti: karakter kombinasyonları (her karaktere özel: meslek silahı + silah + eşya; src/synergy/synergy.gd, docs/TASARIM.md "Karakter kombinasyonları"). Test: --synergy-test, --combo-banner.
- Her kaydırmalı ekranda buton/kart üstünden sürükleyince kaydırma (src/autoload/drag_scroll.gd, DragScroll; buton basılmış sayılmaz).
- Mağaza sıkışık düzen (2 satır kart + dolu silah şeridi: küçük resim/yazı, eşya listesi 2 satır, kart üstünden kaydırma). Test: --shop-screen.
- Bitti: karakter silah havuzları (WeaponDB.POOLS, her karakter yalnızca kendi 12-13 silahı; mağaza/başlangıç/sandık) + slot tavanı 5
  + denge (5 slot telafisi ×1,15, yakın +%10 hasar/menzil, alev ×0,85, taarruz/SMG ×0,90; docs/TASARIM.md "Karakter silah havuzları").
- Bitti: yeni ana menü 'Kızıl ufuk' (kullanıcı seçti): arka plan assets/ui/menu/menu_bg.png (tools/menu_bg/menu_bg.js, SVG -> PNG)
  + canlı közler (MenuBackground); logo = ana görseldeki yazı (assets/ui/menu/logo.png, tools/make_brand.py üretir; TitleLogo).
- DEVAM EDEN (UNUTMA): görselleri ChatGPT ile yenileme (kullanıcı üretir, ben keser/oyuna koyarım; rehber docs/GORSEL_URETIM.md).
  GERİ DÖNÜŞ SÖZÜ: kullanıcı 'eskiye dön' derse HER ŞEY (karakterler, zombiler, boss'lar, silahlar, haritalar, zeminler, nesneler)
  eski hâline döner. Her yeni görsel PropArt.ENABLED'a bağlanmalı (yeni kodda da!). Eski kod çizimleri silinmez; PropArt.ENABLED=false
  (src/game/props/prop_art.gd) her şeyi eskiye çevirir. Yeni görsellerden önceki son commit: d06269f.
  Önce Şehir nesneleri (2 mesaj), sonra diğer haritalar, KARAKTERLER, ZOMBİLER + boss'lar, SİLAHLAR. Işık/gölge efektleri bende.
- Çizilmiş figür animasyonu: PropArt.draw_rig (resim parçalara bölünür: bacaklar sırayla adım, kollar savrulur, kafa sallanır, nefes); oyuncu her karede, zombi/boss 2 atlas karesi + yalpalama. Yana dönüş: draw_rig "turn" (gövde daralır+eğilir, kafa/ön kol öne, arka kol gövde arkasında); oyuncuda yatay hıza göre, zombilerde sabit 0,55 (aynalama görünür olsun).
- Yandan karakterler (kullanıcı ChatGPT ile üretti, marketing/art_src/chars_side): assets/chars/side/<id>.png -> `python3 tools/split_side.py` gövde/arka bacak/ön bacak katmanları + src/player/char_side_data.gd (kalça). AdventurerVisual._draw_side: yatay yürüyüşte yandan (sola aynalı), dikeyde karşıdan; bacaklar kalçadan zıt salınır; kollar (tools/split_side.py ARMS omuz/yumruk noktaları, _ab/_af katmanları) omuzdan bacaklara zıt salınır. Test: --walk-dir=1,0 --character=ID.
- Görsel değişikliklerden sonra CI ekran görüntülerini (screens/*.png, gh-pages) kontrol et.
- Arkadaş geri bildirimi 2 (Aralık 2026): varil fitili 1 sn; zombi doğma X işareti (SpawnMarker) ve kanalizasyon yeşil uyarı dairesi çizilmez
  (oyuncular drop sanıyordu); sıralamada "Benim" sekmesi yok, "Bu Hafta" sekmesi haftalık rekor + kurallar + MEYDAN OKUMA butonu gösterir;
  dünya satırında tehlike 5'e kırpılır (Supabase kuralı 0-5, Tehlike 6-8 skorları reddediliyordu). 41 eşya ikonu: tools/weapon_art/item_icons.js
  -> `node tools/weapon_art/gen_items.js` -> assets/ui/icons/items/<id>.png (ItemIcon, PropArt.ENABLED'a bağlı). Eğitim run'ının ilk mağazasında
  birleştirme + satma dersi (src/ui/tutorial/tutorial_merge.gd, hediye kopya + hediye silah; test: --tut-merge --weapons=pistol:1).
- Kasma düzeltmesi (2026-12-18): çizilmiş zombiler rengi kullanmadığı için atlas anahtarında renk yok ("art") -> atlas dalga
  ortasında dolup yeniden kurulmuyor; ZombieVisual.preload_art() resimleri oyun başında yükler; çizilmiş sıradan zombiler tek boyda (ART_BAKE_R=30) çizilip ölçeklenir. Eğitim start_run'da "görüldü"
  sayılır (yarıda çıkınca tekrar başlamasın; Ayarlar > Eğitim ile tekrar).
