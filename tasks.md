# tasks.md — M_HaydiNamaza Kanonik Görev Listesi (SSOT)

> **Aktif Yol Haritası:** Detaylı Flutter/Google Play fazları [Besmele/TASKS_FLU.md](Besmele/TASKS_FLU.md) içindedir. Bu dosya `IST-001` SSOT gereği kök dizindeki ana takip listesidir.

## Faz 8 — Google Play Hazırlık & Yayın (`TASKS_FLU.md`)
- [ ] `gp` branch oluşturma, Google Play signing & keystore hizalama (TASK 8.1)
- [ ] Mağaza bağlantıları, Data Safety (`Eco-SDK` anonim analitik) & AAB release (TASK 8.2 – 8.5)

## IST-001 Anayasa & Ekosistem Uyum Görevleri
- [x] Kök `tasks.md` SSOT belgesi oluşturuldu (`2026-12-09`)
- [x] `img/ElArabiye.svg` eklendi ve `AllApp/templates/shared_settings/v2/` ile `CORE.md`/`AGENTS.md` hizalandı
- [ ] Ayarlar ekranı üstüne bayraksız `TR / EN / AR` açılır dil seçici + `img/ElArabiye.svg` ve `Shared Settings v2` 4 ortak bölümünün UI doğrulaması
- [ ] `Eco-SDK` entegrasyonu (`app_id = haydi_namaza`, `eco_device_id`, 7 günlük `/api/v1/telemetry/heartbeat`, `org.msklabs.eco.identity` ContentProvider)
- [ ] `docs/kullanim_kilavuzu/{tr,en,ar}/` çok dilli kullanım kılavuzu, `build_pdf.ps1` ve uygulama içi çevrimdışı yardım ekranı doğrulaması
