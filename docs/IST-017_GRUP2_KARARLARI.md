# IST-017 — Haydi Namaza Grup 2 (`2.1–2.7`) & Ortak Modül Kararları

> **Kaynak (SSOT):** `D:\Code\mskaymaz\istisare\istisareler\017-haydi-namaza-mevcut-sistem-mimarisi.md` (`IST-017`, `2026-12-29`)
> **Bağlayıcı İlke:** Bu dosyadaki kararlar `M_HaydiNamaza` ve `D_HaydiNamaza` için ortaktır. Onaylanmamış yeni yapı veya varsayım eklenmez.

---

## 1. Ortak Modül Görünürlük, Alt Bar & İndirme Standardı

- **Alt bar:** Ortada sabit **Ana Sayfa** (`solid/blur` arka plan), sağda/solda yatay kayan modül ikonları (`2 + 1 + 2 = 5` görünür; kenar solma ipucu + `>=48dp` dokunma hedefi).
- **Keşfedilebilirlik:** İlk açılışta **tüm modül ikonları görünür**; istemeyen kullanıcı Ayarlar'dan gizler.
- **Hazır / yerleşik modüller:**
  - `2.4 Dini, Resmi & Özel Günler Takvimi` *(vakitler gibi yıllık güncellenen JSON)*
  - `2.5 Yakındaki Camiler` *(`IST-014`; kullanıcı harita indirmez — `OSM` / R2 `PMTiles` çevrimiçi + baktığı bölgenin `5–50 KB` mini JSON'u)*
  - `2.6 Kaza Takibi`
  - `2.7 İbadet & Güzel Amel Takibi`
- **Kısmen hazır (büyük veri isteğe bağlı):**
  - `2.1 Kur'an-ı Kerim & Tilavet` *(arayüz hazır; Mushaf sayfaları ve tilavet sesleri isteğe bağlı iner)*
- **Açıklama kartlı isteğe bağlı indirme (`R2 SHA-256`):**
  - `2.2 Dualar` ve `2.3 Tesbihat & Zikirmatik` *(boyut bilgisi + "İndir" butonu; çevrimdışı kalır)*
- **Kaldır / Sıfırla:**
  - `2.1, 2.2, 2.3, 2.5` için **"İndirilen Veriyi Kaldır"** (depolama açar).
  - `2.6, 2.7` için kazara kayıt silmeyi önlemek adına **"Gizle"** ve **"Verileri Sıfırla"** ayrıdır (yedek uyarılı).

---

## 2. Modül Bazlı Kesinleşen Kararlar (`2.1–2.7`)

### 2.1 Kur'an-ı Kerim & Tilavet
- **Ses (tilavet):** R2'de **ses tutulmaz** (`10 GB` kota); `sure_ayet.mp3` açık CDN'lerden (`AlQuran.cloud` / `EveryAyah`, kaynak + hafız atfıyla) çekilir. Hafız listesi küçük R2 `reciters_manifest.json` dosyasından gelir. İndirilmiş modda `.part → rename` + bütünlük kontrolü; akışta aktif ayet + `2–3` ayet `prefetch`. Depolama yöneticisi ve okuma sırasında `wakelock`.
- **Metin & yer imi:** Uygulamaya gömülmez; ilk açılışta tek onay kartıyla indirilir + `SHA-256` doğrulanır. Sınırsız yerel yer imi (özel etiket, sayfa + opsiyonel ayet, `24–30` renk, doğrudan gitme).
- **Mushaf hattı & lisans:** `QUL/QPC` ve `islam4u.com` elendi. Plan A (Diyanet yazılı izni bekleniyor): `605 sf` bilgisayar hatlı / saf vektör (`3.33 MB` çerçeveli deneme PDF). Plan B (yedek): `SIL OFL 1.1` fontlar (`Amiri Quran`, `Kitab`, `Scheherazade New`) + açık lisanslı metin.

### 2.2 Dualar
- **Kapsam & bağımsızlık:** Mevcut bilgi yapısı korunur; yeni modüller mevcut yapılardan bağımsız gelişir (içerik benzer şekilde kullanılabilir).
- **Kart alanları & dil:** **Arapça asıl metin + kullanıcının dilinde anlam (`TR/EN/AR` vb.) + zorunlu Ayet/Hadis kaynak etiketi.**
- **Latin okunuş yasağı:** Temel Arapça metinlerde (**Ayet, Hadis, Dua**) **Latin okunuş konulmaz** *(ileride Arapça okuma öğretme modülü ayrı düşünülebilir)*.
- **Ses:** İlk sürümde **yalnızca metin**; seslendirme sonraki sürümde **TTS** olabilir.
- **Okuma & arama:** Kompakt **`A- / A+` font kontrolü** (`textScaleFactor` makul `clamp` ile) + favoriler + gruplanmış liste (`~100` dua ölçeği). Arama yalnızca **kullanıcının dilindeki dua başlıklarında** çalışır.
- **Veri & doğrulama:** Tüm dualar aday liste olarak toplanıp **güvenilir Ayet/Hadis kaynaklarından doğrulanır ve kullanıcı onayıyla** seçilir. Temel paket açıklama kartlı isteğe bağlı indirme (`R2 SHA-256`); kalan onaylı dualar için **"Daha Fazla Dua Yükle"** genişleme paketi sunulur.

### 2.3 Tesbihat & Zikirmatik
- 5 vakit + kaynaklı tesbihatlar, sınırsız favori ve zincirleme geçiş, `1→N` / `N→0` sayaç, durdur/devam, kilit/odak modu (`showWhenLocked`, AMOLED, 2 sn basılı tut/kaydır çıkış).
- **Eklenenler:** Hedef sayıya ulaşınca isteğe bağlı **ses/titreşim uyarısı**, **günlük/haftalık toplam zikir geçmişi**, **özel zikir ekleme** (*v1: metin girişi [ad + hedef + opsiyonel Arapça/anlam notu] + hazır listeden özelleştirme; fotoğraf ekleme v1'de yok*).
- Açıklama kartlı isteğe bağlı indirme (`R2 SHA-256`).

### 2.4 Dini, Resmi & Özel Günler Takvimi
- Yerleşik + **vakitler gibi yıllık güncellenen** `religious_days_YYYY.json`, `Nager.Date` ve `TR/EN/AR` özel günler JSON'u; filtreli renkli kronolojik liste (açık yeşil/mavi/portakal).
- **Eklenenler:** **Hicri tarih gösterimi**, isteğe bağlı **hatırlatıcı/bildirim** (*"yarın kandil/bayram"*; minimal arka plan uyarısıyla) ve **kullanıcının kendi özel gününü eklemesi** (*doğum günü/yıl dönümü/not, yerel kayıt*).

### 2.5 Yakındaki Camiler (`IST-014`)
- Yerleşik gelir; reklamsız `OSM + PMTiles` çevrimiçi harita (kullanıcı harita indirmez), `Worker + D1 + R2` (`5–50 KB` mini JSON), anonim UUID + `1 / 2–3 / 5` onay mekanizması.
- **Yerinde katkı kartı:** Arka plan GPS/geofence **kullanılmaz**; yalnız kullanıcı uygulamayı / Yakındaki Camiler ekranını açtığında ve camiye `~100–150 m` yakınsa sakin bir soru kartı çıkar (*tekrar sormaz; "Şimdi değil / Bir daha sorma"*). Cevap seçenekleri: **`Evet / Hayır / Emin değilim`**; çelişkili yanıt ilgili alanı *"doğrulama bekleniyor"* durumuna düşürür.
- **Netleşen soru seti:**
  - *Erkek / Kadın ayrı işaretlenenler (tek kartta iki sütun):* **Cami / Mescit alanı**, **Abdesthane**, **WC / Tuvalet**, **Ayrı giriş (kadın)**, **Bebek bakım / emzirme alanı** *(ops. kadın bölümünde başörtüsü/tesettür imkânı)*.
  - *Genel alanlar:* **Açık / kapalı durumu**, **Engelli erişimi**, **Otopark**, **Klima / ısıtma**, *(ops.)* **Abdesthanede sıcak su**.

### 2.6 Kaza Takibi
- Yerleşik gelir (*Gizle / Verileri Sıfırla* ayrı, yedek uyarılı); fıkıh/ilmihal rehberi yok.
- Parçalı borç hesaplayıcı, **yeni kaza ekleme (`+1`)** ve **kılınan/tutulan düşme (`-1`)**, takvim + çetele, günlük vakit entegrasyonu, widget `-1`.
- **Yedekleme:** `JSON` (geri yükleme) + `CSV` (tablo) + isteğe bağlı **Google Drive yedeği**; **PDF** yalnız isteğe bağlı **son durum raporu** içindir.
- **Çıkarılan:** Çoklu profil v1'den çıkarıldı.

### 2.7 İbadet & Güzel Amel Takibi
- Yerleşik gelir (*Gizle / Verileri Sıfırla* ayrı, yedek uyarılı); **`2.6` ile ortak `JSON/Drive` yedeği**, **alt barda bağımsız ikon**, **kullanıcının kendi özel amelini eklemesi**, tek dokunuş / miktar hedefi, `365` günlük ısı haritası, mazeret duraklatması, mutlak gizlilik (sosyal paylaşım yok).
- **Katalog kaynağı & geliştirme:** `docs/amel_kutuphanesi.md` (`8` kategori, `41` madde) temel alınır:
  - Tüm maddeler **`2.2 Dualar` gibi Ayet ve Hadis kaynaklarından doğrulanıp kullanıcı onayıyla** seçilir (**zorunlu kaynak etiketi**).
  - Üstte **2 ana grup** kurulur: **Manevi** ve **Sosyal Etkileşim** *(alt kategoriler bu iki çatı altında genişletilebilir)*.
  - Şema alanları: `category_id`, `checkbox|quantity`, `daily|weekly|monthly|occasional`, `TR/EN/AR` anahtarları; başlangıçta seçilebilir aktif liste.
