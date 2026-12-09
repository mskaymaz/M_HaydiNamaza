# Diyanet 2027+ Vakit, Kıble ve Cloudflare R2 Veri Mimarisi

> **Hedef Kitle:** `M_HaydiNamaza` ve `D_HaydiNamaza` üzerinde çalışan AI kod ajanları.  
> **Kaynak Veri Deposu:** `mskaymaz/avkat` (`D:\Code\mskaymaz\Avkat`)

---

## 1. Veri Okuma ve Yedekleme Öncelik Sırası (Diyanet Yöntemi)

Diyanet yöntemi seçiliyken uygulama vakitleri şu kesin sırayla çözmelidir:

1. **Yerel Türkiye Paketi (Yalnızca `countryId == "2"`):** Uygulama içi `assets/data/prayer/diyanet/<yıl>/` dizininden ağ isteği olmadan okunur.
2. **Cloudflare R2 CDN (`2026+`, Tüm Dünya — 8.608 Konum):** Yerelde yoksa (yurt dışı veya yerel pakette bulunmayan yıl/konum) tek HTTP GET ile yılın verisi (`2026` için Aralık 2026, `2027+` için tam yıl) çekilir ve bellek/disk önbelleğine alınır.
3. **Canlı Üçüncü Parti Yedek API:** R2 yanıt vermezse `https://ezanvakti.imsakiyem.com/api/prayer-times/<cityId>/daily` denenir.
4. **Son Çare:** `Aladhan` API veya cihaz içi astronomik hesaplama (`PrayerEngine`).

---

## 2. Cloudflare R2 Uzak Vakit Yapısı (Yerli + Yabancı)

- **URL Kalıbı:** `https://media.msklabs.org/prayer/<yıl>/cities/<cityId>.json`
  - Örnek (TR - Adana): `https://media.msklabs.org/prayer/2027/cities/9146.json`
  - Örnek (DE - Elmshorn): `https://media.msklabs.org/prayer/2027/cities/10989.json`
- **Özellikler:** Her dosya tek bir `cityId` için 1 tam yıl (365/366 gün) içerir (~23 KB, `Content-Type: application/json`, `Cache-Control: public, max-age=31536000`).
- **JSON Şeması ve Dizi Sırası:**

```json
{
  "id": "9146",
  "year": 2027,
  "days": [
    ["2027-01-01", "06:19", "07:45", "12:47", "15:18", "17:39", "19:00"]
  ]
}
```

| İndeks | Alan | Format / Açıklama |
| :--- | :--- | :--- |
| `0` | Tarih | `YYYY-MM-DD` |
| `1` | İmsak (`fajr`) | `HH:MM` (yerel saat) |
| `2` | Güneş (`sunrise`) | `HH:MM` |
| `3` | Öğle (`dhuhr`) | `HH:MM` |
| `4` | İkindi (`asr`) | `HH:MM` |
| `5` | Akşam (`maghrib`) | `HH:MM` |
| `6` | Yatsı (`isha`) | `HH:MM` |

---

## 3. Yerel Türkiye Paketi Dizin ve JSON Yapısı (`M_HaydiNamaza`)

- **Dizin:**
  - `assets/data/prayer/diyanet/<yıl>/index.json`
  - `assets/data/prayer/diyanet/<yıl>/provinces/<il_slug>.json` (81 il, 869 konum)
- **`pubspec.yaml` Kuralı:** Flutter alt klasörleri otomatik taramadığı için her iki dizin de açıkça listelenmelidir:
  - `assets/data/prayer/diyanet/<yıl>/`
  - `assets/data/prayer/diyanet/<yıl>/provinces/`
- **`index.json` Şeması:** `provinces[]` içinde `id`, `slug`, `name`, `code`, `file` (`"provinces/<il_slug>.json"`), `districts[]` (`id`, `slug`, `name`, `code`).
- **`provinces/<il_slug>.json` Şeması:** `locations[]` içinde `id`, `slug`, `name`, `code` ve yukarıdaki 7 elemanlı `days[]` dizisi.

---

## 4. Küresel Kıble Pusulası Verisi (208 Ülke, 8.608 Konum)

- **Uygulama İçi Dosya (`M_HaydiNamaza`):** `assets/data/qibla/locations.latest.json` (~1.97 MB)
- **Kaynak (`Avkat`):** `processed/qibla/global_qibla_index.latest.json`
- **JSON Şeması:**

```json
{
  "metadata": { "totalLocations": 8608, "isComplete": true },
  "locations": [
    {
      "locationId": 9146,
      "locationCode": "ADANA",
      "locationName": "ADANA",
      "stateCode": "ADANA",
      "stateName": "ADANA",
      "countryName": "TÜRKİYE",
      "qibla": {
        "angleDegrees": 164.0,
        "geographicAngleDegrees": 164.0,
        "distanceToKaabaKm": 1784.0
      }
    }
  ]
}
```

- **Pusula Hesabı:** `rotation = (qibla.angleDegrees - deviceHeading)` (0..360 derece normalize).

---

## 5. Masaüstü (`D_HaydiNamaza`) Entegrasyon Notu

- Masaüstü uygulaması aynı `https://media.msklabs.org/prayer/<yıl>/cities/<cityId>.json` R2 uç noktasını kullanarak tüm dünya (`8.608` konum) için tek HTTP isteğiyle yıllık önbellekleme yapabilir (`days` dizi sırası yukarıdaki tabloyla birebir aynıdır).
- Kıble görünümü/hesabı eklendiğinde `Avkat/processed/qibla/global_qibla_index.latest.json` (veya `locations.latest.json`) şeması doğrudan kullanılabilir.
