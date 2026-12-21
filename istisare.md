# İstişare: M_HaydiNamaza & D_HaydiNamaza Ortak Multiplatform Mimari Değerlendirmesi

Tarih: 2026-12-08

## 1. İki Deponun 10 Maddelik Genel Özeti

1. **Teknoloji Farkı:** `M_HaydiNamaza` tamamen **Flutter/Dart** tabanlı (Android/iOS/Desktop/Web adayı), `D_HaydiNamaza` ise **Python + PySide6** tabanlı bir Windows masaüstü uygulamasıdır (`.exe` üretir).
2. **Yönetim ve Doküman Yapısı:** Her iki repo da `AGENTS.md` + `Besmele/` (`STATE.md`, `WORKBOARD.md`, görev/handoff dosyaları) düzeniyle çalışır; `M_HaydiNamaza` tarafı sadeleştirilmiş (`CORE.md`, `DECISIONS.md`, `TASKS_FLU.md`), `D_HaydiNamaza` ise eski `TASK-xxx` ve `PUSH_LOG` yapısını korur.
3. **Kod Düzeni (`M_HaydiNamaza`):** `lib/` altında modüler bir geçiş vardır; `prayer_engine`, `daily_content`, `qibla` ve `shared_settings` ayrışmış durumdadır, kalan servisler `lib/app/` ve `lib/presentation/` altındadır (`lib/` altında 600 satırı aşan Dart dosyası kalmamıştır).
4. **Kod Düzeni (`D_HaydiNamaza`):** `src/` ve `qml/` klasörleri şu an boş iskelet halindedir; çalışan kodların tamamı kök dizinde `ana_pencere_part*.py`, `ayarlar_paneli_part*.py`, `vakit_servisi.py` gibi parçalı Python dosyaları olarak durmaktadır.
5. **Ortak Veri Kaynağı (`Avkat` & `R2`):** Her iki repo da `mskaymaz/avkat` verisini temel alır; `D_HaydiNamaza` içindeki `docs/DIYANET_R2_VERI_MIMARISI.md` dokümanı **2027+ için Cloudflare R2 (`media.msklabs.org`)** ve **küresel kıble indeksini** her iki uygulama için ortak standart olarak tanımlar.
6. **Günlük İçerik (Ayet/Hadis/Esma):** `M_HaydiNamaza` içinde onaylı JSON havuzu (`assets/data/daily_content/approved/`), tekrar önleme motoru ve Flutter/Dart tabanlı inceleme-yayınlama aracı (`bin/daily_content_review_tool.dart`) hazırdır; `D_HaydiNamaza` tarafında bu özellik henüz yoktur.
7. **Ortak Ayarlar (`AllApp v2`):** `M_HaydiNamaza` tüm MSK Labs uygulamaları için standart 4 bölümlü (`Hakkımızda`, `Uygulama Bilgileri ve Güncelleme`, `Uygulamalarımız`, `Destek Olabilirsiniz`) `AllApp v2` yapısını kullanır; `D_HaydiNamaza` kendi `ui_core.py` ve `update.json` yapısını kullanır.
8. **Android vs iOS Durumu (`M_HaydiNamaza`):** Android tarafı 12 Kotlin dosyası (`MainActivity.kt`, `PrayerAlarmScheduler`, `PrayerSilenceManager`, `AdhanDownloader` vb.) ve 3 ana ekran widget'ı ile çalışır durumdadır; **iOS (`ios/Runner/AppDelegate.swift`) ise henüz boş şablondur**.
9. **Masaüstü Özellikleri (`D_HaydiNamaza`):** Windows'a özel tek örnek kilidi (`tek_ornek_kilidi.py`), pencere boyutlandırma (`ui_resize_controller.py`), `edge-tts` / Windows SAPI sesli okuma (`ttsOkuma.py`) ve `pygame` ses oynatma yapısına sahiptir.
10. **Ortak Çatı Fırsatı:** İki ayrı dilde (Dart + Python) bakım yapmak yerine, `M_HaydiNamaza`'daki Flutter/Dart çekirdeği (`prayer_engine`, `daily_content`, `qibla`, `shared_settings`, `R2 2027+`) ortak temel alınıp platform farkları (`Android`, `iOS`, `Windows/Desktop`) ince bir adaptör katmanına ayrılabilir.

---

## 2. Multiplatform (Android + iOS + Desktop) İçin Kritik Teknik Bulgular

### A. Platform Bağımlılıkları ve iOS Kısıtları (`M_HaydiNamaza`)
* **`MethodChannel` Asimetrisi:** `lib/app/native_prayer_notification_scheduler.dart` ve `lib/app/native_adhan_downloader.dart` doğrudan `mhaydinamaza/prayer_notifications` kanalını çağırır. Bu kanal yalnızca Android `MainActivity.kt` içinde tanımlıdır; iOS `AppDelegate.swift` içinde karşılığı yoktur.
* **Sessiz Mod / DND:** iOS uygulamaların sistem zil sesini veya Rahatsız Etme (DND) modunu programatik olarak açıp kapatmasına izin vermez (`PrayerSilenceManager` Android'e özeldir). UI bu özelliği bir platform yeteneği (`capability`) üzerinden kontrol edip iOS/Desktop'ta gizlemelidir.
* **64 Bildirim Limiti (iOS):** iOS `UNUserNotificationCenter` aynı anda en fazla **64 bekleyen yerel bildirim** tutar. Mevcut `prayerTimesPrefetchDays = 30` (180+ bildirim) yaklaşımı iOS'ta eski bildirimlerin düşmesine yol açar; iOS adaptörü 7–10 günlük kayan pencere ile planlama yapmalıdır.
* **Ezan Sesi & Tam Ekran Hatırlatma:** iOS yerel bildirim sesleri `.caf`/`.wav`/`.aiff` formatında ve en fazla 30 saniye olmalıdır (`AdhanDownloader` ile indirilen `.mp3`/`.ogg` dosyaları iOS bildirim sesi olarak doğrudan çalmaz). Tam ekran kilit ekranı aktivitesi (`PrayerVisualReminderActivity`) iOS'ta bulunmaz.
* **Ana Ekran Widget'ları:** Android `AppWidgetProvider` yerine iOS için `WidgetKit` (SwiftUI + App Group) gerekir.
* **Config & Mağaza Linkleri:** `lib/core/config/config_registry.dart` içindeki varsayılan `timeZone: 'Europe/Istanbul'` konuma göre dinamikleştirilmeli; `lib/features/shared_settings/shared_settings_app_config.dart` içindeki `.apk` güncelleme fallback URL'i platforma göre (Play Store / App Store / Desktop Release) ayrılmalıdır.

### B. Ortak Veri Mimarisi (`Avkat` + `Cloudflare R2`)
1. **Vakit Verisi (`2026+`):** `D_HaydiNamaza/docs/DIYANET_R2_VERI_MIMARISI.md` içinde tanımlanan ortak öncelik sırası tüm platformlar için standart alınmalıdır:
   1. Yerel önbellek / paket
   2. Cloudflare R2 CDN (`2026+`, `https://media.msklabs.org/prayer/<yıl>/cities/<cityId>.json`)
   3. Canlı yedek API (`ezanvakti.imsakiyem.com`)
   4. Son çare (`Aladhan` / yerel astronomik hesaplama)
2. **Günlük İçerik Verisi (Ayet / Hadis / Esma-Sıfat):** Mevcut GitHub (`raw.githubusercontent.com/mskaymaz/AllApp/main/data/daily_content/v1`) üzerinden çekilen onaylı günlük içerik paketleri (`ayahs.v1.approved.json`, `hadiths.v1.approved.json`, `esmaul_husna.v1.approved.json`, `sequence.v1.json`) de **Cloudflare R2 (`media.msklabs.org`)** üzerinden sunulacak; yerel `assets/data/daily_content/approved/` (ve geçiş sürecinde GitHub) yedek katman olarak korunacaktır.

---

## 3. Önerilen Ortak Çatı Yapısı

1. **Saf Dart Ortak Çekirdek (Tam Özellik Eşitliği):** `prayer_engine`, `prayer_times` (R2 + Avkat + Aladhan + Cache), `daily_content` (R2 tabanlı Ayet/Hadis/Esma-Sıfat), `qibla`, `shared_settings` (`AllApp v2`), `l10n` (TR/EN/AR) ve eklenecek tüm yeni modüller; `M_HaydiNamaza` (Android/iOS) ve `D_HaydiNamaza` (Desktop) dahil **tüm platform yapılara eksiksiz** sunulacaktır.
2. **Platform Soyutlama Katmanı (`lib/core/platform/`):**
   * `PrayerReminderScheduler` (Android AlarmManager / iOS UNUserNotificationCenter / Desktop bildirim)
   * `SystemSilenceCapability` (Android destekli, iOS/Desktop desteklenmiyor)
   * `AdhanAudioAdapter` (Platforma uygun format/oynatma)
   * `HomeWidgetBridge` (Android RemoteViews / iOS WidgetKit)
   * `AppStoreLinks` (Android / iOS / Desktop güncelleme ve mağaza bağlantıları)
3. **Uygulama Kabuğu (`AppConfig`):** `M_HaydiNamaza`, `D_HaydiNamaza` ve gelecek iOS hedefi arasındaki farklar (uygulama adı, paket/bundle ID, tema paleti, mağaza URL'leri) merkezi konfigürasyon üzerinden enjekte edilir.
4. **Ortak Yönetişim Şablonu:** `M_HaydiNamaza`'daki sadeleşmiş `AGENTS.md` + `CORE.md` + `STATE.md` + `Besmele/` yapısı tüm hedefler için tek standart olarak kullanılır.

---

## 4. Netleştirilmiş Modül Mimarisi (Ana Sayfa Dışı & Bağımsız Yapılar)

### A. Yerleşim Prensibi
* **Ana Sayfa Korunur:** Ana sayfada yalnızca **Vakitler + Sayaç + Günün İçeriği** yer alır; yeni modüllerin hiçbiri ana sayfayı kalabalıklaştırmaz.
* **Net Modül Sınırları:** Her yeni özellik "ortaya karışık" değil, kendi bağımsız klasörü/sayfası (`lib/features/<modül>/`) olan, menü/çekmece üzerinden açıldığında yüklenen ayrı bir modül olarak tasarlanır (Masaüstünde yan panel/sekme).

### B. Net Modül Listesi ve Veri Stratejisi
| # | Modül / Yapı | Kaynak & Boyut | Kapsam ve Durum |
| :--- | :--- | :--- | :--- |
| 1 | **Tesbihat & Zikirmatik** (`tasbihat/`) | **Yerleşik** (~20–50 KB) | Namaz tesbihatı ve serbest zikirmatik. *(Taslak onaylı, detaylandırılacak)* |
| 2 | **Dualar** (`duas/`) | **R2 On-Demand** (~200–400 KB) | Kategori bazlı metin + meal (`approved` + kaynak metadata). *(Detaylandırılacak)* |
| 3 | **Kur'an-ı Kerim** (`quran/`) | **R2 On-Demand** (~1–4 MB metin) | Sure/tam metin + TR/EN meal, *"Kaldığım Yer"* & hatim takibi. **Sesli/canlı tilavet düşünülmemektedir.** |
| 4 | **Hicri Takvim & Dini Günler** (`religious_calendar/`) | **Yerleşik / Avkat Hicri** | Kandiller, Üç Aylar, Ramazan ve Aşure takvimi + gün kartı. *(Detaylandırılacak)* |
| 5 | **Yakındaki Camiler** | **Harici Harita / Kısayol** | Sonraki sohbette ayrıntılı istişare edilecek. |

* **Kapsam Dışı Bırakılanlar:** **Pratik İlmihal** (`ilmihal/`) ve **Kur'an Sesli/Canlı Tilavet** düşünülmemektedir.
* **Netleştirilecek Not (`worship_tracker`):** Önceki taslakta geçen *Kaza namazı/oruç ve "Kıldım" takibi* başlığı henüz karara bağlanmamıştır; istenirse sonraki sohbette değerlendirilecektir.

### C. Mevcut Kartlara Eklenecek Küçük İyileştirmeler (Ayrı Modül Değil)
* **Ramazan Akıllı Sayaç:** Ramazan ayında ana sayaç kartında *"İftara / Sahura Kalan Süre"* vurgusu ve sahur uyarısı.
* **Kart Paylaşımı:** Günün Ayeti/Hadisi/Duası kartını sade görsel kart olarak paylaşma.

---

## 5. `M_Rekatsay` Standart Ayarlar & Ortak Servis Hizalaması
* `D:\Code\mskaymaz\M_Rekatsay` içindeki **uygulamaya özel ayarlar** (`ayarlar_genel_bolumu`, `ayarlar_renk_bolumu`, `ayarlar_kalibrasyon_bolumu`, `ayarlar_gelismis_bolumu` vb.) **taşınmayacaktır**; `M_HaydiNamaza` kendi uygulamaya özel ayarlarını korur.
* Yalnızca aşağıdaki **ortak standart bölümler** `M_Rekatsay` yapısından birebir alınarak yerleştirilecektir:
  1. **Uygulama Dili** *(en üstte, **açılır liste / dropdown** şeklinde)*
  2. **Biz Kimiz** (`ayarlar_biz_kimiz_bolumu`)
  3. **Diğer Uygulamalarımız** (`ayarlar_diger_uygulamalar_bolumu`)
  4. **Güncelleme ve Uygulama Bilgileri** (`ayarlar_uygulama_bilgileri_bolumu`)
  5. **Bize Ulaşın** *(iletişim / geri bildirim)*
  6. **Destek Olabilirsiniz** (`ayarlar_destek_bolumu` / `ayarlar_dua_destek_bolumu`)
* **Ortak Servisler (`ozellikler/ortak/servisler/`):** `eco_telemetri_servisi`, `guncelleme_servisi` ve `analiz_servisi` sözleşmeleri birebir hizalanır.

---

## 6. Avkat → Cloudflare R2 Üretim ve Uygulama Dağıtım Yapısı (2026-12-09)

> **AI Kod Ajanları İçin Referans:** Yeni güncellenecek tüm uygulamalar (`M_HaydiNamaza`, `D_HaydiNamaza` ve gelecek iOS hedefi) vakit ve uzak veri okumasında aşağıdaki yerleşimi ve Cloudflare R2 altyapısını standart olarak kullanır.

### A. Avkat Kaynak ve Çıktı Yerleşimi (`D:\Code\mskaymaz\Avkat`)
* **Türkiye Ham Verileri:** `raw\prayer\daterange\<yıl>\<il_slug>\daterange_<ilce>_<cityId>_<yıl>.latest.json` (`81` il, `869` konum).
* **Yurt Dışı Ham Verileri:** `raw\prayer\daterange\<yıl>\global\<countryId>\daterange_<cityId>_<yıl>.latest.json` (`7.739` konum; `2026` için yalnızca Aralık `2026-12-01`–`2026-12-31` çekildi, Karadağ/`33391` API'de 404 döndüğü için `2026`'da `7.738` yurt dışı konumu üretildi).
* **R2 Hazır JSON Çıktıları:** `processed\prayer\r2\<yıl>\cities\<cityId>.json` (`2026`: `8.607` dosya, `2027`: `8.608` dosya; şema: `{"id":"<cityId>","year":<yıl>,"days":[["YYYY-MM-DD","fajr","sunrise","dhuhr","asr","maghrib","isha"], ...]}`).
* **Üretim ve Yükleme Scriptleri (`Avkat\scripts\`):**
  * `2026` (Aralık): `fetch_dec2026_r2.py` (TR yerel + global Awqat DateRange çekimi) ve `upload_2026_r2.py` (`wrangler r2 object put` ile `msklabs-media/prayer/2026/cities/` yüklemesi).
  * `2027` (Tam Yıl): `build_2027_app_packages.py` ve `upload_2027_r2.py`.
  * Yükleme durum logları: `Avkat\logs\r2_2026_uploaded.txt` ve `Avkat\logs\r2_2027_uploaded.txt`.

### B. Cloudflare R2 (`media.msklabs.org`) ve Uygulama Entegrasyonu
* **Canlı R2 Uç Noktaları:**
  * `https://media.msklabs.org/prayer/2026/cities/<cityId>.json` (Aralık 2026 — `8.607` konum aktif, `Cache-Control: public, max-age=31536000`).
  * `https://media.msklabs.org/prayer/2027/cities/<cityId>.json` (Tam yıl 2027 — `8.608` konum aktif).
* **Uygulama İstemcisi (`M_HaydiNamaza`):**
  * `lib/app/diyanet_prayer_times_client.dart` içinde `date.year >= 2026` için R2 birincil uzak kaynak olarak aktiftir (`${date.year}/$districtId` yıllık önbellek anahtarı sayesinde `2026 → 2027` geçişi kesintisiz çalışır).
  * `assets/data/prayer/diyanet/2027/` (`pubspec.yaml` içinde tanımlı) Türkiye için çevrimdışı yerel paket olarak korunur; `2026` için `provinces/` paketi tutulmadığından doğrudan R2 kullanılır.
  * R2'da bulunmayan nadir konumlarda (ör. `2026` için `33391`) istemci otomatik olarak `ezanvakti.imsakiyem.com` veya yerel astronomik hesaplamaya (`PrayerEngine`) düşer.

---

## 7. İstişare Edilen Maddeler Özeti (Karar & Devam Listesi)
> **"Neleri istişare etmiştik?"** sorusunun tek bakışta özeti; kalan detaylar sonraki sohbette analiz edilip `TASKS` yapısına dönüştürülecektir:

1. **Ortak Multiplatform Çatı:** `M_HaydiNamaza` Flutter/Dart çekirdeği + `lib/core/platform/` soyutlaması ile Android, iOS ve `D_HaydiNamaza` (Desktop) arasında **tam özellik eşitliği** (kararlaştırıldı).
2. **Cloudflare R2 Vakit Altyapısı (`2026+`):** Aralık 2026 (`8.607` konum) ve Tam Yıl 2027 (`8.608` konum) `media.msklabs.org` üzerine yüklendi; `date.year >= 2026` istemcisi R2'ya bağlandı (tamamlandı).
3. **Günlük İçerik R2 Geçişi:** Ayet/Hadis/Esma-Sıfat paketlerinin GitHub yerine Cloudflare R2 üzerinden sunulması, yerel/GitHub'ın yedek kalması (kararlaştırıldı, kod geçişi yapılacak).
4. **`M_Rekatsay` Ortak Ayarlar Hizalaması:** Yalnızca *Uygulama Dili (en üstte açılır liste)*, *Biz Kimiz*, *Diğer Uygulamalarımız*, *Güncelleme ve Uygulama Bilgileri*, *Bize Ulaşın*, *Destek Olabilirsiniz* bölümleri ve ortak servisler (`eco_telemetri`, `guncelleme`, `analiz`) birebir alınacak; uygulamaya özel ayarlar taşınmayacak (kararlaştırıldı).
5. **Kapsam Dışı Bırakılanlar:** *Pratik İlmihal* ve *Kur'an Sesli/Canlı Tilavet* çıkarıldı; *worship_tracker* (kaza/ibadet takibi) henüz karara bağlanmadı.
6. **Sonraki Sohbette Detaylandırılıp `TASKS`'a Eklenecekler:** *Tesbihat & Zikirmatik*, *Dualar*, *Kur'an (metin + meal + yer imi/hatim)*, *Hicri Takvim & Dini Günler*, *Yakındaki Camiler*, *Ramazan akıllı sayaç* ve *kart paylaşımı*.
7. **Taslak / İstişareye Açık:** *Uzaktan Duyuru & Tebrik Sistemi* (aşağıda Bölüm 8 — somutlaştıktan sonra merkezi `istisare` reposuna taşınacak).

---

## 8. Taslak İstişare: Uzaktan Duyuru & Tebrik Sistemi (Henüz Karara Bağlanmadı)

> **Durum:** 🟡 **İstişareye Açık Taslak** — Netleştirilip somutlaştırılana kadar merkezi `istisare` reposuna aktarılmaz; yalnızca `M_HaydiNamaza` içinde değerlendirilir.

- **Amaç:** Admin/web panelinden (`MSKLabsDesk` veya `AllApp`) Ramazan, Cuma, Bayram tebriği veya bilgilendirme duyuruları yayınlayıp **Mobile, Desktop ve Web** uygulamalarında belirlenen alan ve periyotlarla göstermek (güncelleme/reklam/ödeme mekanizması değildir).
- **Önerilen Veri Akışı (`Free-First`):** Statik `announcements.json` (CDN / Cloudflare R2), istemcide `<= 5000ms` non-blocking arka plan kontrolü ve ağ yoksa sessiz atlama.
- **Taslak Sözleşme Alanları:** `id`, `target_apps` (`["*"]` veya liste), `target_platforms` (`mobile`/`desktop`/`web`), `slot` (`banner`/`dialog`), `start_at`–`end_at`, `cooldown_hours`, `max_shows`, `dismissible: true`, `title`/`body` (`tr`, `en`, `ar`).
- **İstişare Edilecek Açık Sorular:**
  1. Duyurular uygulama içinde hangi yerleşimde (`ana sayfa üst banner`, `açılış diyaloğu`, `bildirim/kart`) gösterilecek?
  2. Tekrar periyodu ve kapatma davranışı (*bir daha gösterme* vs *belirli süre sonra tekrar göster*) nasıl işleyecek?
  3. Yayın kaynağı `MSKLabsDesk` paneli + `R2` mi yoksa `AllApp` statik JSON mu olacak?

---

## 9. 5 Gruplu Ana İstişare Yol Haritası (Madde Madde Görüşülecek)

> **Çalışma Protokolü:** Önce Grup 1'den Grup 5'e kadar tüm maddeler sırayla ve ayrıntılı olarak istişare edilecek, her maddenin kararı bu dosyaya (`istisare.md`) işlenecektir. Tüm istişare maddeleri tamamlanmadan uygulama/kodlama aşamasına geçilmeyecektir; tüm maddeler tamamlandıktan sonra `tasks.md` güncellenip yapım aşamasına geçilecektir.
> **Aktif İstişare Noktası:** **Grup 1 (`1.1–1.13`) ve Grup 2 (`2.1–2.7`) tamamlandı**; sıradaki: **Grup 3 — Madde 3.1 (`lib/core/platform/` soyutlama katmanı)** *(2026-12-14)*.

### Grup 1 — Madde 1.1 & 1.2 Kararları (Üst Panel + Widget + Kerahat Vakti)
- [ ] **1.1.a** Üst panel ile sistem çubuğu (status bar) arasındaki boşluk, kutular arası standart boşlukla aynı açıklıkta ayarlanacak.
- [ ] **1.1.b** Üst panel, vakitler paneli ve günlük bilgi kartı dahil tüm ana kartların köşe yuvarlatması günlük bilgi kartının köşe yuvarlatmasıyla eşitlenecek.
- [ ] **1.1.c** 3 Kerahat vakti (Güneş sonrası, Öğle/İstiva öncesi, Akşam/İsfirar öncesi) için ayrı ayrı süre ayarı (`varsayılan: 45 dk`; hızlı seçim `25 / 45 dk` veya serbest dakika) sunulacak.
- [ ] **1.1.d** Kerahat aktifken geri sayım sayacı turuncu/kehribar (`#FF9800` / `#FFB300`) rengine dönecek.
- [ ] **1.1.e** Dil yönüne göre kayan `"KERAHAT VAKTİDİR"` yazısı eklenecek (`TR/EN`: sağdan sola, `AR`: soldan sağa).
- [ ] **1.1.f** Kayan yazı desteklenmeyen alanlarda (veya tercihen) belirli aralıkla görünüp kaybolan (yanıp sönen) uyarı kullanılacak ve kullanıcı ayarlardan sıklığı değiştirebilecek.
- [ ] **1.2.a** Android widget'larında da kerahat renk değişimi + kayan yazı uygulanacak; iOS `WidgetKit`'te OS kısıtı nedeniyle renk değişimi + sabit vurgulu uyarı etiketi gösterilecek.

### Grup 1 — Madde 1.3 & 1.4 Kararları (Orta Vakitler Paneli, Ayarlar & Nafile Vakitler)
- [ ] **1.3.a** Ana vakit listesinde iki vakit satırı arasındaki boşluk üstten `2–3 px`, alttan `2–3 px` olacak şekilde daraltılacak.
- [ ] **1.3.b** Vakitler panelinin dikey yüksekliği yalnızca 6 sabit vaktin sığacağı boyuta ayarlanacak *(ek/nafile vakitler kaydırılarak görülür)*.
- [ ] **1.3.c** Vakitler panelinde sağdan sola / soldan sağa kaydırmayla 7 günlük vakit geçişi aynen korunacak.
- [ ] **1.3.d** Vakitler paneli üstündeki tarih bandı yatay kaydırıldığında `Hicri / Miladi` ↔ `Miladi / Hicri` sırası değişecek ve tercih kalıcı olarak saklanacak.
- [ ] **1.3.e** Her vakit satırının sağında o vakit için aktif ayarların (Hatırlatma/Ses, Titreşim, Ezan, Sessiz Kal) `%50–60` küçültülmüş soluk ikonları gösterilecek *(sessiz + titreşim açık seçilse bile sessiz ikonu görünür)*.
- [ ] **1.3.f** Haftalık / 30 günlük / Tarih aralığı vakitler tablosu, ana ekranda yer kaplamayacak şekilde vakitler paneli tarih bandının sağ köşesine yerleştirilen **Takvim/Tablo ikonu** ile ayrı pencere/alt sayfa olarak açılacak.
- [ ] **1.3.g** Tablo penceresinde **"Nafile vakitler dahil"** seçeneği bulunacak (her gün için otomatik hesaplanır); kullanıcı tabloyu **Dikey** (günler solda) veya **Yatay** (günler üstte) düzende **PDF** olarak kaydedip paylaşabilecek.
- [ ] **1.4.a** Tek kartlı Vakit Ayarları penceresi: en üstte açılır vakit seçici (6 sabit + nafile vakitler) ve yanında `+` Vakit Ekle butonu olacak.
- [ ] **1.4.b** Ayar penceresinde saat yazısı vakit ismi boyutuna küçültülecek, Ses ve Titreşim yan yana konacak, Ezan için net çağrışımlı yeni ikon kullanılacak.
- [ ] **1.4.c** Namazda Sessiz Kal (*Sessiz*, *Titreşimi de kapat*, *Ezandan X dk önce / Y dk süre*) aynı ayar kartına entegre edilecek; en altta **"Tüm vakitlere uygula"** butonu bulunacak.
- [ ] **1.4.d** Nafile/ek vakit kurallarına `betweenPrayers` (iki vakit arası) eklenecek; hazır şablonlar (*Teheccüd: İmsak -45 dk*, *İşrak: Güneş +45 dk*, *Kuşluk/Duha: Güneş–Öğle arası*, *Evvabin: Akşam +15 dk* + *Özel Vakit*) kullanıcı tarafından sonradan düzenlenebilir olacak.
- [ ] **1.4.e** Uçak modu OS kısıtı nedeniyle otomatik yapılmayacak; Android'de DND ile ses+titreşim kapatılıp süre bitince eski ayarlara otomatik dönülecek, iOS'ta bu seçenek gizlenip Focus/Kestirmeler rehberi sunulacak.
- [ ] **1.4.f** Önceden hatırlatma açıldığında dakika seçiminin altında *"TTS Metni"* alanı (`TR/EN/AR` varsayılan `{vakit}`/`{dk}` şablonlu, düzenlenebilir, `▶` önizlemeli ve *"Tüm vakitlere uygula"* destekli) açılacak; Android'de arka plan TTS, iOS'ta ön plan TTS veya kısa `.caf/.wav` bildirim sesi kullanılacak.
- [ ] **1.4.g** Diğer vakit ayarları gibi kullanıcı tarafından açılıp kapatılabilen *"Görsel Uyarı"* seçeneği eklenecek: gösterilecek uyarı metnini kullanıcı belirleyebilecek; kayan yazı, renk/banner vurgusu ve destekleyen cihazlarda flaş atma gibi görsel uyarı türleri sunulacak *(UI yerleşimi ilgili aşamada netleştirilecek)*.

### Grup 1 — Madde 1.5 Kararları (Günlük Bilgi Kartı & R2 SHA-256)
- [ ] **1.5.a** Kart üstü dil butonları: uygulama dili `TR` ise `2` buton (`TR` | `AR`), `EN` ise `2` buton (`EN` | `AR`), `AR` seçiliyse **tek buton (`AR`)** olacak; seçilen butonun metni gösterilecek.
- [ ] **1.5.b** Kart üzerindeki yenile butonu kaldırılacak; üst başlık yanındaki içerik yardım ikonu `3-4 px` aşağıya alınacak ve TTS sesli okuma ikonu üst başlık satırına taşınacak.
- [ ] **1.5.c** Besmele hizasında soldan sağa `[<] (10 px) [(i)] — Besmele — [Share] (10 px) [>]` simetrik düzeni kurulacak; `<` ve `>` yuvarlak geçiş butonları kaydırma ile aynı işlevi görecek, `(i)` solda ve `Share` sağda sabit kalacak.
- [ ] **1.5.d** Mevcut yazı boyutları ve uzun metinlerdeki kart içi kaydırma yapısı korunacak; TTS için `tr-TR`, `en-US/GB` ve Fasih Arapça (`ar-SA`/`ar-001`) dillerinde erkek sesi önceliklendirilecek.
- [ ] **1.5.e** Günlük bilgi verileri ilk açılışta gömülü paketten okunacak; arka planda R2 `manifest.json` üzerinden SHA-256 doğrulamalı güncelleme yapılacak (hata halinde yerel pakette kalınır).

### Grup 1 — Madde 1.6 Kararları (Sosyal Medya Paylaşımı)
- [ ] **1.6.a** Günlük bilgi kartı (Ayet/Hadis/Esma metni + altındaki mevcut kaynak/temel bilgi yapısı) şık bir görsel kart olarak paylaşılacak; Besmele satırında sağ geçiş butonunun `10 px` solundaki `Share` ikonuyla sistem paylaşım penceresi açılacak.
- [ ] **1.6.b** Paylaşımda görsel kartla birlikte kısa paylaşım metni gönderilecek; metinde **Haydi Namaza** indirme/tanıtım ve **MSKLabs Uygulamalar Vitrini** için iki tıklanabilir kısa link yer alacak *(görsel üzerinde QR kod / şık marka rozeti alternatifi yapım aşamasında detaylandırılacak)*.

### Grup 1 — Madde 1.7 Kararları (Vakit Kaynak Önceliği & R2 Fallback)
- [ ] **1.7.a** `Diyanet` yönteminde vakitler şu kesin sırayla çözülecek: (1) **Yerel TR Paketi** (`assets/data/prayer/diyanet/<yıl>/`), (2) **Cloudflare R2 CDN** (`https://media.msklabs.org/prayer/<yıl>/cities/<cityId>.json`), (3) **imsakiyem** (`ezanvakti.imsakiyem.com`), (4) **Aladhan** veya cihaz içi **PrayerEngine** (`IST-009` kaynak/sapma bildirimiyle).
- [ ] **1.7.b** İstemci canlı Diyanet API'sini doğrudan çağırmayacak (`IST-006`); R2 öncelikli akışta kısa timeout sonrası sıradaki yedeğe sessiz geçiş yapılacak.

### Grup 1 — Madde 1.8 Kararları (Yıllık Önbellek, Çevrimdışı Tampon & Konum Kotası)
- [ ] **1.8.a** R2 (`~23 KB/yıl`) ve yerel TR paketi tek seferde **yıllık** önbelleğe alınacak; 7 günlük yatay kaydırma ile takvim ikonundaki `7 / 15 / 30 gün` ve geniş tarih aralığı tabloları ek ağ isteği olmadan yerelden beslenecek *(yıl taşmasında diğer yılın dosyası da tek seferde çekilip önbelleğe eklenir)*.
- [ ] **1.8.b** R2 dışı yedek kaynak (`imsakiyem` / `Aladhan`) devredeyken **30 günlük** tampon önbellek tutulacak ve kalan gün `7`'nin altına düştüğünde arka planda yenilenecek; sistem bildirimleri OS sınırları gereği **7–10 günlük** kayan pencereyle kurulacak.
- [ ] **1.8.c** `UUID v4` kurulum kimliğiyle `1` ana konum, en fazla `10` favori konum ve yıllık en fazla **`50` benzersiz konum** indirme kotası uygulanacak *(`CORE.md` `IST-009` notu `50` olarak hizalanacak)*.
- [ ] **1.8.d** Konum indirmeleri tekil/sıralı (`1–2` eşzamanlı istek + kısa debounce) yapılacak; ek günlük/haftalık indirme kotası konulmayacak.

### Grup 1 — Madde 1.9 Kararları (Diyanet Hicri Takvim Verisi)
- [ ] **1.9.a** Hicri tarih birincil kaynağı olarak Diyanet verisi (`Avkat` → gömülü `assets/data/hijri/hijri_YYYY.json` + R2 `hijri_YYYY.json`) kullanılacak; uygulama kurulum/ilk vakit çekiminde ve yıl geçişinde güncel yılı yerelde önbelleğe alacak.
- [ ] **1.9.b** Diyanet Hicri ay adları (`1..12`) uygulama diline (`TR / EN / AR`) göre gösterilecek.
- [ ] **1.9.c** `_toHijri` algoritmik hesabı (`2026`'da 256, `2027`'de 90 gün sapma) birincil akıştan kaldırılıp yalnızca Diyanet verisi bulunmayan uzak/geçmiş yıllar için son çare yedeği olarak bırakılacak.

### Grup 1 — Madde 1.10 Kararları (Özel Gün ve Geceler)
- [ ] **1.10.a** Veri kaynağı olarak `Avkat` → gömülü `assets/data/religious_days/religious_days_YYYY.json` + Cloudflare R2 (`religious_days_YYYY.json`) akışı kullanılacak; kurulum/ilk veri çekiminde ve yıl geçişinde cihaza önbelleklenecek.
- [ ] **1.10.b** Özel gün/gece notu, günlük bilgi kartının üst kenarında mevcut Ayet/Hadis/Esma düzenini ve kontrollerini bozmayan ince, sade bir şerit olarak yalnızca aktif/yaklaşan gün penceresinde görünecek.
- [ ] **1.10.c** Ayarlarda varsayılan **`2 gün önce`** olan hatırlatma penceresi kullanıcı tarafından `0–7 gün` arasında ileri/geri ayarlanabilecek veya tamamen kapatılabilecek.
- [ ] **1.10.d** Gösterilen gün adı ve kısa anlaşılır not `TR / EN / AR` dillerinde yayınlanacak.

### Grup 1 — Madde 1.11 Kararları (Sayfa Altı Sabit Bar & Modül Yerleşimi)
- [ ] **1.11.a** Ana sayfa altında ince, çok kaba olmayan, devamlı görünür sabit alt bar yer alacak *(Masaüstünde sol yan menü/sekme olarak karşılık bulur)*.
- [ ] **1.11.b** Ortada sabit ve dikkat çekici **Ana Sayfa** ikonu bulunacak; solunda `3`, sağında `3` olacak şekilde **sabit `7` ikon** tek satırda (kaydırmasız) yerleşecek *(dar ekranlarda taşma olursa yatay kaydırma yedeği devrede kalır)*.
- [ ] **1.11.c** Yan ikon modülleri (`6` adet): **Kur'an-ı Kerim**, **Dualar & Tesbihat** *(dua eden el + tesbih entegre ikonu, iki yapı bir arada)*, **Dini & Resmi Günler Takvimi**, **Kaza & İbadet Takibi** *(2.6 + 2.7 birleşik: geçmiş + günlük kılınan/kazaya kalan)*, **Yakındaki Camiler** ve **Kıble** *(Kıble üst bardan alt bara taşınır; Ayarlar üst barda kalır)*.
- [ ] **1.11.d** Kullanıcı Ayarlar ekranından alt bardaki yan modül ikonlarının diziliş sırasını kendi isteğine göre düzenleyebilecek.

### Grup 1 — Madde 1.12 Kararları (Ayarlar Üst Dil Seçici & Shared Settings v2)
- [ ] **1.12.a** Ayarlar en üstünde bayraksız `TR / EN / AR` açılır dil seçici (`AR` etiketi `img/ElArabiye.svg`) yer alacak *(görsel tasarımı yapım aşamasında özenle detaylandırılacak)*.
- [ ] **1.12.b** Orta bölümde uygulamaya özel ayarlar (Vakit/Bildirim, Kerahat süreleri, Alt Bar ikon sıralama, Özel Gün penceresi ve **Görsel Uyarı / TTS okuma metni şablonları**) akordeon gruplar halinde toplanacak; vakit kartında ise sade **Aç/Kapa + `⚙ Özelleştir`** kısayolu bulunarak ilgili ayara doğrudan atlanacak *(yapım aşamasında detaylandırılacak)*.
- [ ] **1.12.c** En altta `AllApp v2` 4 standart bölüm (*Biz Kimiz / Bize Ulaşın*, *Destek Olabilirsiniz*, *Güncelleme ve Uygulama Bilgileri*, *Diğer Uygulamalarımız*) akordeon yapıda yer alacak.

### Grup 1 — Madde 1.13 Kararları (Çift Kanallı Güncelleme & Eco-SDK)
- [ ] **1.13.a** Güncelleme kontrolü derleme kanalı bayrağıyla (`store` vs `direct`) ayrışacak: `gp`/App Store sürümü mağaza sayfasına, `Direct` sürümü ise R2 / `MSKLabsApps` GitHub Release indirmesine yönlenecek.
- [ ] **1.13.b** `Eco-SDK` (`haydi_namaza`) `IST-017` kuralına göre açılışta `launch_count` biriktirip ilk/yeniden kurulumda, sürüm değişiminde ve `7` günde `1` heartbeat gönderecek *(kapanışta gönderim ve ayarlarda opt-out anahtarı yok)*.

### Grup 2 — Madde 2.1 Kararları (Kur'an-ı Kerim Okuma & Tilavet)
- [ ] **2.1.a** Meal ve tefsir yer almayacak; yalnızca R2'dan tek seferde indirilen hafif çevrimdışı Arapça Kur'an metni (`~1–2 MB`) kullanılacak.
- [ ] **2.1.b** Yatay ve dikey yönelim ile iki parmakla büyütme/küçültme (`pinch-to-zoom`) desteklenecek *(aynı okuma/yakınlaştırma yapısı Dualar & Tesbihat'ta da kullanılacak)*.
- [ ] **2.1.c** **Cüzler**, **Sureler** ve **sınırsız çoklu "Kaldığım Yer / Sık Okunanlar"** listeleri (*Yasin, Nebe, Mülk, Vakıa* vb.) bulunacak; kullanıcı **ayet numarasına/sonuna dokunarak ayet bazlı işaretleme** yapabilecek.
- [ ] **2.1.d** Ücretsiz/açık erişimli ayet-bazlı (`sure_ayet.mp3`, `EveryAyah` / `Islamic Network` / R2) ses arşiviyle sayfa, cüz veya sure bazlı tek ortak önbelleğe indirme ve arka planda kesintisiz dinleme sunulacak *(yayın öncesi seçilecek hafız/arşiv kullanım izni doğrulanacak; arayüzden ayet takip zorunluluğu yok)*.
  - *Arşiv & Barındırma Referansı:* `32–40 kbps` tam hatim ≈ `500–650 MB/hafız`, `64 kbps` ≈ `900 MB–1 GB/hafız`, `128–192 kbps` ≈ `1–2.5 GB/hafız`. Öne çıkan hafızlar: *El-Husari, Alafasy, Abdulbasit (Murattal/Mücevved), Minşavi, Es-Sudeys, Şuraym, El-Gamidi (40kbps), Eş-Şatıri, El-Huzeyfi (32kbps), El-Acemi, Fares Abbad, Maher Al-Muaiqly, Yasser Ad-Dussary*. **Kesin Akış:** Birincil olarak `AlQuran.cloud` / `EveryAyah` açık CDN + cihaz önbelleği *(ücretsiz uygulamada ek müracaat gerekmez, metin değiştirilmez, paywall konmaz, Hakkımızda/Kaynaklar'da hafız+kaynak belirtilir)*; ek olarak R2'da **`<= 2 GB`** sınırıyla `32–40 kbps` `2–3` hafız (veya `64 kbps` `1–2` hafız) barındırılır. **Google Drive** yalnızca ham yedek olarak tutulur.

### Grup 2 — Madde 2.2 Kararları (Dualar Modülü)
- [ ] **2.2.a** Alt barda **Dualar & Tesbihat** birleşik ikonu altında ayrı sekme olarak açılacak; yatay/dikey mod ve `pinch-to-zoom` desteklenecek.
- [ ] **2.2.b** Kategoriler: *Kur'an Duaları*, *Hadis Duaları*, *Günlük Dualar* (*sabah-akşam, yemek, yolculuk, uyku, cami, istihare, şifa* vb.).
- [ ] **2.2.c** Her duada **Arapça metin + opsiyonel Latin okunuş + kullanıcının dilinde (`TR / EN / AR`) anlamı + kaynak bilgisi**, ayrıca favorilere ekleme ve paylaşma özelliği bulunacak.
- [ ] **2.2.d** **Çekirdek Paket Stratejisi:** İlk sürümde genel kabul görmüş ve yaygın en temel `~30–40` dua (*Hısnü'l-Müslim* / *Diyanet* / onaylı `daily_content` havuzu) `approved` + kaynak metadata'sıyla sunulacak; yeni onaylanan dualar zamanla `R2` (`manifest.json` SHA-256 doğrulamalı) üzerinden eklenecek.

### Grup 2 — Madde 2.3 Kararları (Tesbihat & Zikirmatik)
- [ ] **2.3.a** Alt barda **Dualar & Tesbihat** birleşik ikonu altında 2. sekme olarak açılacak; yatay/dikey mod, `pinch-to-zoom` ve `TR/EN/AR` anlam desteği bulunacak.
- [ ] **2.3.b** **İçerik & Kaynak Genişlemesi:** 5 vakit namaz tesbihatı + ayet/hadis kaynaklı tesbihatlar yerleşik (`~20–50 KB`) başlayacak; yenileri Dualar gibi `approved` + kaynak metadata + `R2` (SHA-256) ile eklenecek.
- [ ] **2.3.c** **Sınırsız Favori & Zincirleme Akış:** Kullanıcı istediği kadar favori zikri kendi hedef sayısıyla (*ör. 33, 77, 99, 100*) ekleyebilecek; biri tamamlandığında titreşim + uyarı sesiyle otomatik sıradaki favori zikre geçecek.
- [ ] **2.3.d** **Sayaç & Durdur/Devam:** Serbest/hazır hedef seçimi, durdur/devam et (kaldığı yerden devam) ve `1→N` ileri / `N→0` geri sayım yönü tercihi sunulacak.
- [ ] **2.3.e** **Kilit / Odak Modu:** Android'de kilit ekranı üstü (`showWhenLocked`) + karartılmış AMOLED ekran (+ ses tuşu); iOS'ta tam ekran karartılmış odak kilidi kullanılacak. Çekilen zikrin metni/anlamı isteğe bağlı görünür olacak; yanlışlıkla çıkmayı önlemek için *"2 sn basılı tut / kaydırarak kilidi aç"* güvenli çıkışı uygulanacak.

### Grup 2 — Madde 2.4 Kararları (Dini, Resmi & Özel Günler Takvimi)
- [ ] **2.4.a** Dinamik aylık ızgara yerine sade, hızlı **filtreli kronolojik liste** kullanılacak; üstte **Dini Günler**, **Resmi Günler** ve **Özel Günler** (*Öğretmenler, Anneler, Hemşireler, Engelliler Günü* vb.) onay kutuları bulunacak.
- [ ] **2.4.b** Seçilen kategoriler tarih sırasıyla (Miladi + Diyanet Hicri tarih) listelenecek; koyu/siyah metinle **Dini Günler açık yeşil**, **Resmi Günler açık mavi**, **Özel Günler açık portakal** satır tonunda ayrıştırılacak.
- [ ] **2.4.c** **Çok Ülkeli Veri:** Dini günler `religious_days_YYYY.json` (`1.10`), Resmi günler ücretsiz `Nager.Date` (`date.nager.at`, `100+` ülke, yıllık önbellekli), Özel günler küçük `TR/EN/AR` JSON'dan alınacak; varsayılan ülke aktif konumdan gelir, kullanıcı üstten değiştirebilir.

### Grup 2 — Madde 2.5 Kararları (Yakındaki Camiler & Ortak Harita Altyapısı — `IST-014`)
- [ ] **2.5.a (Kapsam & Reklamsız İlke):** `M_HaydiNamaza` yalnızca reklamsız cami, mescit ve ibadet yeri sosyal faydalarını (*bay/bayan yeri, WC, abdesthane, engelli girişi, otopark*) sunar; `OSM + Worker + D1 + R2` arka ucu `IST-014` (`En Yakın`) ile ortak kullanılır.
- [ ] **2.5.b (Zemin Tepsisi + GPS Asetat & Çift Harita):** Sokak/bina altlığı ile `D1 + R2` mekan verimiz birbirinden bağımsızdır (`lat, lon` GPS koordinatına çivili; dış harita değişse bile veri kaybolmaz). İlk fazda ücretsiz **OSM** altlığıyla çıkılır; aktif bölgelerde/Türkiye'de açık kaynak **`Protomaps PMTiles`** (`BSD-3`, `~1–2 GB`, `$0` R2 barındırma + `© OpenStreetMap` atfı) devreye alınır. Düşük trafikli yurt dışı bölgelerde `OSM` + sakin `IST-009` kaynak uyarısı (*"Temel harita verisi (`OSM`); yerel doğrulama bekleniyor"*) gösterilir.
- [ ] **2.5.c (Bölgesel Mini JSON, Yüksek Trafik & Kotalar):** Mekan verileri `Geohash`/il-ilçe bazlı **`5–50 KB` mini JSON**'lara bölünüp `Cloudflare CDN + R2` üzerinden statik sunulur (`$0` egress, `Worker` okumalarda harcanmaz, `50K–200K` eşzamanlı kullanıcıda `<50 ms` yanıt). Verisi olmayan yeni bölgelerde `Worker` tek seferlik `OSM Overpass` çekimiyle `R2` dosyasını oluşturur. `1 milyon` mekan `~0.5–1 GB` tutar (`10 GB R2` + `5 GB D1` ücretsiz sınır; aşım durumunda `Backblaze B2` `10 GB` ücretsiz entegrasyonu veya `$0.015/GB/ay` R2 kullanılır).
- [ ] **2.5.d (Güvenlik, Kayıtsız Kimlik & Aşamalı Doğrulama):** İlk açılışta `Android Keystore / iOS Keychain` üzerinde sessiz `UUID v4` + gizli anahtar üretilir (üyelik/şifre yok, isteğe bağlı puan yedekleme kodu). Gönderimlerde `UUID + rate-limit + GPS yakınlık (~100–200 m)` kilidi uygulanır. Onay eşiği (`~50 m` çap): **`1`** oy → `D1` aday kuyruğu; **`2–3`** farklı cihaz → **Ön Onaylı** (`R2`); **`5`** farklı cihaz → **Kesin Doğrulanmış**; **`3`** itiraz → askıya alma/yeniden oylama; **`20+`** doğrulanmış katkı (*Güvenilir Katkıcı*) → yeni kayıt doğrudan **Ön Onaylı**.

### Grup 2 — Madde 2.6 Kararları (Kaza Namazı & Kaza Orucu Takibi)
- [ ] **2.6.a (Kapsam Sınırı — Fıkıh/Rehber Yok):** Uygulama içinde yüzeysel veya derin fıkıh/ilmihal/S.S.S. metni yayınlanmaz *(mezhep ihtilaflarından kaçınmak ve kaynağına yönlendirmek için tüm dini hüküm/hesap seçimleri nötr araç olarak kullanıcının kendi tercihine bırakılır)*.
- [ ] **2.6.b (Esnek Borç Hesaplama Sihirbazı):** Parçalı/kesintili yıl-ay aralıkları, isteğe bağlı Vitir ve özel hal/lohusalık gün düşümü, Seferi (2 rekat) desteği ve hesap sonrası **tam manuel düzenleme** sunulur.
- [ ] **2.6.c (Çetele, Takvim & Günlük Vakit Entegrasyonu):** **Sabah, Öğle, İkindi, Akşam, Yatsı, Vitir** + **Kaza Orucu** sayaçları; tek dokunuş (`-1` / `+1`), geri al (`undo`), *"1 tam gün düştüm"* toplu güncellemesi, görsel **takvim + sayaç çift modu**, günlük kılınamayan farzı kazaya aktarma ve *"Her vaktin ardından 1 kaza"* hatırlatıcısı yer alır.
- [ ] **2.6.d (Esnek Tempo, Widget & Kayıpsız Yedek):** *"Günde X vakit / Haftada Y gün"* esnek temposuna göre dinamik **tahmini bitiş tarihi** ve seri (`streak`) gösterilir; ana ekran widget'ından doğrudan `-1` düşülebilir. Veriler tamamen çevrimdışı saklanır; `JSON / CSV / PDF` dışa-içe aktarma, çoklu profil ve isteğe bağlı **Google Drive / iCloud** app-only yedeği desteklenir.

### Grup 2 — Madde 2.7 Kararları (İbadet & Güzel Amel Takibi)
- [ ] **2.7.a (Konumlandırma & Ayrım):** Günlük tesbihat takibi **Dualar & Tesbihat (`2.2–2.3`)** altında kalır; **2.7 (İbadet & Güzel Amel Takibi)** ise alt bar'da **2.6 (Kaza Takibi)** ile birleşik ikon altında **2. sekme** olarak yer alır.
- [ ] **2.7.b (Geniş Amel Kütüphanesi & Özel Amel):** `docs/amel_kutuphanesi.md` içinde yer alan `8` kategorili (`40+` şablon: *Aile/Sıla-i Rahim, Müslüman Kardeşlik, Komşuluk, Sadaka/İnfak, Dil/Ahlak, Nafile/Kur'an, Çevre/Merhamet, İş/Emanet/Kul Hakkı*) hazır amel listesi sunulur; kullanıcı günlük/haftalık/aylık özel amel de ekleyebilir.
- [ ] **2.7.c (Çift Tamamlama, Hedef & Isı Haritası):** Tek dokunuşlu *"Yaptım"* veya hedefli *"Miktar/Sayaç"* (ör. Kur'an `5/20` sayfa) desteklenir. Süreli kişisel hedefler (*"40 Gün Teheccüd"*), gün sonu cihaza özel muhasebe notu, `365` günlük **ısı haritası (`Heatmap`)** ve **Mazeret/Özel Hal Duraklatması** yer alır.
- [ ] **2.7.d (Mutlak Gizlilik — Paylaşım Yok):** İbadet ve amel verileri yalnızca cihaz içinde çevrimdışı tutulur (isteğe bağlı `JSON`/Drive yedeği); riya/gösteriş olmaması için sosyal paylaşım butonu konmaz.

### Grup 1 — Mevcut Arayüz, Vakitler & Ortak Altyapı Düzeltmeleri
- [x] **1.1** Üst panel yapısındaki düzenlemeler *(kararlaştırıldı)*
- [x] **1.2** Widget yapısındaki (üst panelle ilişkili) düzenlemeler *(kararlaştırıldı)*
- [x] **1.3** Ortadaki vakitlerin yayınlandığı vakitler yapısındaki düzenlemeler *(Ramazan akıllı sayaç dahil — kararlaştırıldı)*
- [x] **1.4** Vakitler yapısındaki ayarlar kısmı ile ilgili düzenlemeler *(hatırlatma/sessiz/ezan/nafile vb. — kararlaştırıldı)*
- [x] **1.5** Günlük bilgi (Ayet/Hadis/Esma-Sıfat) yapısındaki düzenlemeler & R2 (SHA-256) geçişi *(kararlaştırıldı)*
- [x] **1.6** Günlük yayınlanan bilgilerin doğrudan sosyal medyada paylaşılabilmesi *(kararlaştırıldı)*
- [x] **1.7** Vakitlerin Cloudflare R2'dan çekilmesi ve çekilemezse fallback ihtimalleri (`imsakiyem` / `Aladhan` / `PrayerEngine`) *(kararlaştırıldı)*
- [x] **1.8** 7, 15 veya 30 günlük vakitlerin yerel ortama indirilmesi / önbellek düzenlemeleri *(kararlaştırıldı)*
- [x] **1.9** Hicri tarih yapısının Diyanet verisinden çekilmesi düzenlemesi *(kararlaştırıldı)*
- [x] **1.10** Özel gün ve geceler ile ilgili çalışma yapısı (`religious_days_YYYY.json` / kart) *(kararlaştırıldı)*
- [x] **1.11** Yeni eklenecek yapıların sayfa altında uygun bir panel üzerine yerleştirilmesi *(kararlaştırıldı)*
- [x] **1.12** Ayarlar Üst Dil Seçici (`TR/EN/AR` + `ElArabiye.svg`) & `Shared Settings v2` (akordeon + ortak bölümler) *(kararlaştırıldı)*
- [x] **1.13** Çift Kanallı Güncelleme (`gp` vs `Direct/R2/GitHub`) & `Eco-SDK` (`haydi_namaza`, 7 gün) *(kararlaştırıldı)*

### Grup 2 — Eklenecek Yeni Modüller
- [x] **2.1** Kur'an-ı Kerim okuma yapısı *(mealsiz Arapça metin + pinch-to-zoom + çoklu ayet yer imi + ücretsiz tilavet — kararlaştırıldı)*
- [x] **2.2** Dualar modülü *(çekirdek paket + R2 On-Demand SHA-256 — kararlaştırıldı)*
- [x] **2.3** Tesbihler / Tesbihat & Zikirmatik *(zincirleme favori + kilit/odak modu — kararlaştırıldı)*
- [x] **2.4** Hicri Takvim & Dini Günler modülü *(Dini/Resmi/Özel günler renkli kronolojik liste + Nager.Date — kararlaştırıldı)*
- [x] **2.5** Yakındaki Camiler *(kararlaştırıldı — `OSM + PMTiles` çift harita, `R2` mini JSON & `1/2–3/5` onay)*
- [x] **2.6** Kaza takibi *(kararlaştırıldı — fıkıh rehberi hariç; parçalı hesaplayıcı, takvim+çetele, vakit entegrasyonu, widget & çoklu yedek)*
- [x] **2.7** İbadet veya tesbihat takibi / günlük amel takibi *(kararlaştırıldı — tesbihat `2.2–2.3` altında; `2.6` altında 2. sekme, `8` kategorili sosyal/ahlaki amel kataloğu & gizli ısı haritası)*

### Grup 3 — Multiplatform & Veri Mimarisi
- [ ] **3.1** `lib/core/platform/` soyutlama katmanı *(Android / iOS / Desktop yetenek farkları)*
- [ ] **3.2** iOS kısıtları ve adaptasyonu *(64 bildirim limiti, 30 sn `.caf/.wav` ezan, `WidgetKit`, `AppDelegate`)*
- [ ] **3.3** Masaüstü (`D_HaydiNamaza` / Flutter Desktop) pencere sınır koruması & ortak çatı

### Grup 4 — Uzaktan Duyuru & Tebrik Sistemi (Tek Başlık)
- [ ] **4.1** Admin/web paneli → statik JSON (`R2`/`AllApp`), `Mobile + Desktop + Web` yerleşim, periyot & kapatma kuralları

### Grup 5 — Kılavuz, Temizlik & Google Play Yayın Aşaması
- [ ] **5.1** `docs/kullanim_kilavuzu/{tr,en,ar}` + uygulama içi çevrimdışı yardım
- [ ] **5.2** `gp` branch, keystore imzalama, kapalı test (`12+ kişi × 14 gün`) & AAB yayın süreci


