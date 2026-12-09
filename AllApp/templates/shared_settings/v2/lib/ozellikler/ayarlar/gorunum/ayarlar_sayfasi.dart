import 'package:flutter/material.dart';
import 'package:m_rekatsay/l10n/uygulama_yerellestirme.dart';

import '../../../alan_cekirdegi/servisler/oturum_denetleyicisi.dart';
import '../../yardim/gorunum/kullanim_kilavuzu_sayfasi.dart';
import 'ayarlar_biz_kimiz_bolumu.dart';
import 'ayarlar_destek_bolumu.dart';
import 'ayarlar_diger_uygulamalar_bolumu.dart';
import 'ayarlar_dua_destek_bolumu.dart';
import 'ayarlar_gelismis_bolumu.dart';
import 'ayarlar_genel_bolumu.dart';
import 'ayarlar_kalibrasyon_bolumu.dart';
import 'ayarlar_uygulama_bilgileri_bolumu.dart';

final class AyarlarSayfasi extends StatelessWidget {
  const AyarlarSayfasi({super.key, required this.oturumDenetleyicisi});

  final OturumDenetleyicisi oturumDenetleyicisi;

  @override
  Widget build(BuildContext context) {
    final y = UygulamaYerellestirme.of(context)!;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: SingleChildScrollView(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  y.settingsTab,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              const SizedBox(height: 12),
              const AyarlarDilSeciciBar(),
              const SizedBox(height: 14),
              _AyarlarKilavuzKarti(
                baslik: y.userGuideTitle,
                altBaslik: y.userGuideCardSubtitle,
                aciklamaButonu: y.userGuideOpenAction,
              ),
              const SizedBox(height: 14),

              // === ÜST BÖLÜM: YEREL AKTİF AYARLAR ===
              AyarlarGenelBolumu(oturumDenetleyicisi: oturumDenetleyicisi),
              const SizedBox(height: 14),
              const AyarlarDuaDestekBolumu(),
              const SizedBox(height: 14),
              AyarlarKalibrasyonBolumu(
                oturumDenetleyicisi: oturumDenetleyicisi,
              ),
              const SizedBox(height: 14),
              AyarlarGelismisBolumu(oturumDenetleyicisi: oturumDenetleyicisi),
              const SizedBox(height: 14),

              // === ALT BÖLÜM: HARİCİ WEB YÖNLENDİRME KARTLARI ===
              const AyarlarDestekBolumu(),
              const SizedBox(height: 14),
              const AyarlarUygulamaBilgileriBolumu(),
              const SizedBox(height: 14),
              const AyarlarDigerUygulamalarBolumu(),
              const SizedBox(height: 14),
              const AyarlarBizKimizBolumu(),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _AyarlarKilavuzKarti extends StatelessWidget {
  const _AyarlarKilavuzKarti({
    required this.baslik,
    required this.altBaslik,
    required this.aciklamaButonu,
  });

  final String baslik;
  final String altBaslik;
  final String aciklamaButonu;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFEAF2F8),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const KullanimKilavuzuSayfasi(),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFC5D8EA)),
          ),
          child: Row(
            children: <Widget>[
              const Icon(
                Icons.menu_book_rounded,
                color: Color(0xFF1F3A5F),
                size: 26,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      baslik,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1F3A5F),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      altBaslik,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF3B4D63),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Tooltip(
                message: aciklamaButonu,
                child: const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 16,
                  color: Color(0xFF1F3A5F),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
