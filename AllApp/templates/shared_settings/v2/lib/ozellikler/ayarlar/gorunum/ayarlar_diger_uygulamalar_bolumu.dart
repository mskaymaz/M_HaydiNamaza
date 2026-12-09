import 'package:flutter/material.dart';
import 'package:m_rekatsay/l10n/uygulama_yerellestirme.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../uygulama/uygulama_yapilandirmasi.dart';
import 'ayarlar_bilesenleri.dart';
import 'ayarlar_ortak_bolum_karti.dart';

class AyarlarDigerUygulamalarBolumu extends StatelessWidget {
  const AyarlarDigerUygulamalarBolumu({super.key});

  Future<void> _katalogSayfasinaGit(BuildContext context) async {
    final y = UygulamaYerellestirme.of(context)!;
    final dilKodu = Localizations.localeOf(context).languageCode;
    final url = UygulamaYapilandirmasi.dilliWebBaglantisi(
      UygulamaYapilandirmasi.digerUygulamalarWebTabanBaglantisi,
      dilKodu,
    );
    final acildi = await launchUrl(url, mode: LaunchMode.externalApplication);
    if (!acildi && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(y.linkOpenError)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final y = UygulamaYerellestirme.of(context)!;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return AyarlarOrtakBolumKarti(
      baslik: y.otherAppsTitle,
      baslikRengi: akordeonBaslikDigerUygulamalar,
      cocuk: Container(
        color: akordeonIcerikYuzeyi,
        padding: const EdgeInsets.fromLTRB(25, 20, 25, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              y.otherAppsNote,
              textAlign: isRtl ? TextAlign.right : TextAlign.left,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    height: 1.6,
                    fontSize: 15,
                  ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: () => _katalogSayfasinaGit(context),
              icon: const Icon(Icons.apps_rounded, size: 20),
              label: Text(y.otherAppsButtonLabel),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF884976),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
