# STATE.md

last_update: 2026-12-24
project: M_HaydiNamaza
status: main_and_flu_merged_with_istisare
active_phase: flutter_dart_migration_and_multiplatform_prep
active_task: TASKS_FLU-phase-8-google-play-prep-and-release
blockers: []
next_step:
  - Kur'an-ı Kerim Arapça metin PDF'leri (`docs/mushaf/` → `docs/Quran/mushaf/`, 4 dosya, ~48,7 MB) commit/push edildi (`e1a2553`, `2026-12-24 16:14`); yerel ve `origin/main` eşit.
  - `AGENTS.md` ve `IST-001` (`001-uygulama-anayasasi-ve-repo-mimarisi.md`) yeni kurallarla (harici repo/dal sınırı, minimal arka plan uyarısı, sade etkileşim & event farkındalığı, özet risk/alternatif, ölü kod denetimi, zorunlu mikro-parça analizi) güncellendi (`2026-12-13 23:59`).
  - `main` and `flu` branches merged cleanly (`Phase 1-7` + `2027 TR/R2` + `8608 Qibla`).
  - Roadmap tracked in `Besmele/TASKS_FLU.md` and multiplatform consultation notes in `istisare.md` (Grup 1 `1.1–1.13` ve Grup 2 `2.1–2.7` tamamlandı; sıradaki: `Grup 3 — 3.1 lib/core/platform/ soyutlama katmanı` — `2026-12-14`).
  - Step 8: Create `gp` branch for Google Play signing, store URLs, and AAB release (TASK 8.1 - 8.5).

## Current known status
- Diyanet agreement reached; prayer times distributed via public `avkat` repo (`https://github.com/mskaymaz/avkat`) valid through 2026, plus 2027 TR local pack & Cloudflare R2 client (`docs/DIYANET_R2_VERI_MIMARISI.md`).
- Strategic decision: Python and PySide6 tools are deprecated in favor of 100% Flutter & Dart architecture.
- Phase 1 to 7 Completed (Cleanup, Diyanet/Avkat, TTS stop, Swipe arrows, Prayer silence, Kerahat warning, & Flutter Content Review Tool).

## Current known risks
- 2026-06-11 AllApp remote push completed for approved ayah/hadith/esma-sifat publish artifacts; remote commit is `39fe32b`.
- Existing large UI files must be split safely.
- Prayer-time official access/release contract is still unresolved; do not claim official Diyanet equivalence unless access/usage is cleared.
- Diyanet/AwqatSalah official API references are documented; production direction is calculation-based stabilization unless a new official data decision is made.
- Qibla direction must distinguish mathematical bearing from sensor accuracy.
- AllApp public content sync target is `https://github.com/mskaymaz/AllApp.git` branch `main`; latest daily content publish sync commit is `39fe32b`.
- Local approved counts after 2026-06-09 Esma/Sifat import: `ayah=1438`, `hadith=438`, `esma/sifat=381` (`esma=99`, `sifat=282`); AllApp publish artifacts were pushed on 2026-06-11.
- Shared settings alignment completed on 2026-07-14: AllApp v2 now documents the four-section contract, current catalog/manifest/config schemas, examples, and v1 is marked legacy. Haydi Namaza uses the config-driven support action and local update-manifest fallback.

## IST-001 Denetim Hatırlatıcısı (09.12.2026)
> Yeni oturumda çalışmaya başlandığında önce aşağıdaki eksikler `IST-001` (`D:\Code\mskaymaz\istisare\istisareler\001-uygulama-anayasasi-ve-repo-mimarisi.md`) doğrultusunda ele alınır:
- [x] Kök SSOT belgesi `tasks.md` eklendi; `AGENTS.md`, `CORE.md`, `AllApp/templates/shared_settings/v2/` ve `img/ElArabiye.svg` hizalandı.
- [ ] Ayarlar üstü `TR / EN / AR` açılır dil seçici + `img/ElArabiye.svg` ve `Shared Settings v2` UI doğrulaması yapılacak.
- [ ] Kodda `Eco-SDK` (`eco_device_id` + 7 günlük `/api/v1/telemetry/heartbeat`) entegrasyonu yapılacak.
- [ ] `docs/kullanim_kilavuzu/{tr,en,ar}` + uygulama içi yardım doğrulanacak.
