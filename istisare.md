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

### B. Ortak Veri Mimarisi (`Avkat` + `Cloudflare R2 2027+`)
`D_HaydiNamaza/docs/DIYANET_R2_VERI_MIMARISI.md` içinde tanımlanan ortak öncelik sırası tüm platformlar için standart alınmalıdır:
1. Yerel önbellek / paket
2. Cloudflare R2 CDN (`2027+`, `https://media.msklabs.org/prayer/<yıl>/cities/<cityId>.json`)
3. Canlı yedek API (`ezanvakti.imsakiyem.com`)
4. Son çare (`Aladhan` / yerel astronomik hesaplama)

---

## 3. Önerilen Ortak Çatı Yapısı

1. **Saf Dart Ortak Çekirdek:** `prayer_engine`, `prayer_times` (R2 + Avkat + Aladhan + Cache), `daily_content`, `qibla`, `shared_settings` (`AllApp v2`), `l10n` (TR/EN/AR).
2. **Platform Soyutlama Katmanı (`lib/core/platform/`):**
   * `PrayerReminderScheduler` (Android AlarmManager / iOS UNUserNotificationCenter / Desktop bildirim)
   * `SystemSilenceCapability` (Android destekli, iOS/Desktop desteklenmiyor)
   * `AdhanAudioAdapter` (Platforma uygun format/oynatma)
   * `HomeWidgetBridge` (Android RemoteViews / iOS WidgetKit)
   * `AppStoreLinks` (Android / iOS / Desktop güncelleme ve mağaza bağlantıları)
3. **Uygulama Kabuğu (`AppConfig`):** `M_HaydiNamaza`, `D_HaydiNamaza` ve gelecek iOS hedefi arasındaki farklar (uygulama adı, paket/bundle ID, tema paleti, mağaza URL'leri) merkezi konfigürasyon üzerinden enjekte edilir.
4. **Ortak Yönetişim Şablonu:** `M_HaydiNamaza`'daki sadeleşmiş `AGENTS.md` + `CORE.md` + `STATE.md` + `Besmele/` yapısı tüm hedefler için tek standart olarak kullanılır.

---

## 4. Ek Modül Kararları (Ana Sayfa Dışı & İsteğe Bağlı İndirme)

### A. Navigasyon ve Yerleşim Prensibi
* **Ana Sayfa Korunur:** Kur'an, Dualar ve Tesbihat gibi yeni modüllerin **hiçbiri** ana sayfaya (`Vakitler + Sayaç + Günün İçeriği`) yerleştirilmez.
* **Ayrı Sayfa / Sekme Yapısı:** Erişim yalnızca menü/çekmece veya sade bir link üzerinden açılan ayrı sayfa/sekme yapısıyla (`lib/features/tasbihat/`, `lib/features/duas/`, `lib/features/quran/`) sağlanır; modüller yalnızca açıldığında yüklenir.
* **Multiplatform Görünüm:** Mobilde (Android/iOS) ayrı sayfa veya sekmeli görünüm, Masaüstünde (`D_HaydiNamaza`) yan panel veya ayrı sekme olarak aynı Dart kodundan çalışır.

### B. Boyut ve İsteğe Bağlı İndirme (On-Demand) Stratejisi
Uygulamayı şişirmemek ve kullanmayan kullanıcıya veri yüklememek için içerikler Cloudflare R2 (`media.msklabs.org`) üzerinden isteğe bağlı indirilir; bir kez indirildiğinde yerel önbellekte çevrimdışı çalışır:

| Modül | Tahmini Boyut | Karar |
| :--- | :--- | :--- |
| **Tesbihat / Zikirmatik** | ~20–50 KB | **Yerleşik** (yer kaplamaz; namaz tesbihatı + serbest zikirmatik) |
| **Dualar (Metin + Meal)** | ~200–400 KB (JSON) | **İsteğe bağlı R2 indirme** (kategori bazlı, `approved` + kaynak metadata zorunlu) |
| **Kur'an (Tam Metin + TR/EN Meal)** | ~1 MB sıkıştırılmış / ~3–4 MB açık | **İsteğe bağlı R2 indirme** (kullanıcı girince sure veya tam paket olarak indirir) |
| **Kur'an Sesli Tilavet (Varsa)** | 500 MB – 1.5 GB | **Kesinlikle isteğe bağlı** (sure bazlı indirme/dinleme) |

---

## 5. Kullanıcıya Fayda Sağlayacak Ek Özellik Fikirleri (Hafif & Yüksek Güven)

1. **Tek Dokunuşla "Yakındaki Camiler" (0 KB):** Ağır harita SDK'sı olmadan, GPS koordinatını cihazdaki Google Maps / Apple Maps uygulamasına `"yakındaki camiler"` aramasıyla aktaran pratik kısayol.
2. **Dini Günler, Kandiller ve Hicri Takvim Rehberi:** Diyanet/Avkat Hicri takvimine bağlı olarak Üç Aylar, Kandiller, Ramazan ve Aşure gibi günleri önceden hatırlatan ve o güne özel kısa bilgi/dua kartı açan hafif takvim ekranı.
3. **Kaza Namazı & Oruç Takipçisi:** Tamamen cihaz içi çalışan, sade kaza borcu sayacı.
4. **Namaz Alışkanlığı / "Kıldım" İşaretleme (Opsiyonel):** İsteyen kullanıcılar için günlük vakitlerin yanında sade tamamlama işareti ve kişisel özet (tamamen yerel).
5. **Pratik İlmihal / Yolcu Kartları (On-Demand JSON):** Seferilik, sehiv secdesi, cuma/bayram namazı kılınışı ve namazı bozan durumlar gibi 30 saniyelik pratik bilgi kartları.
6. **Zarif Ayet / Hadis / Dua Kartı Paylaşımı:** Günün Ayeti, Hadisi veya Duasını reklamsız/sade bir görsel kart olarak WhatsApp/Telegram'da paylaşma.
7. **Ramazan (İftar / Sahur) Akıllı Modu:** Ramazan ayında ana sayaç kartında *"İftara Kalan Süre"* / *"Sahura Kalan Süre"* vurgusu ve isteğe bağlı sahur uyarısı.
8. **Kur'an "Kaldığım Yer" & Hatim Takibi:** Kur'an modülü indirildiğinde aktif olan son okunan sayfa/ayet yer imi ve günlük sayfa hedefi.

