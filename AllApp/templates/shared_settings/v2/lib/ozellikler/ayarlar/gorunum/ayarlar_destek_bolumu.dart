import 'dart:io';

import 'package:flutter/material.dart';
import 'package:m_rekatsay/l10n/uygulama_yerellestirme.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../uygulama/uygulama_yapilandirmasi.dart';
import 'ayarlar_bilesenleri.dart';
import 'ayarlar_ortak_bolum_karti.dart';

class AyarlarDestekBolumu extends StatelessWidget {
  const AyarlarDestekBolumu({super.key});

  Future<void> _destekSayfasinaGit(BuildContext context) async {
    final y = UygulamaYerellestirme.of(context)!;
    final dilKodu = Localizations.localeOf(context).languageCode;
    final packageInfo = await PackageInfo.fromPlatform();
    final String os = Platform.isAndroid
        ? 'Android'
        : (Platform.isIOS ? 'iOS' : Platform.operatingSystem);

    final url = Uri.parse(UygulamaYapilandirmasi.destekWebTabanBaglantisi)
        .replace(
          queryParameters: <String, String>{
            'app': UygulamaYapilandirmasi.uygulamaKodu,
            'ver': packageInfo.version,
            'os': os,
            'lang': dilKodu,
          },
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
      baslik: y.contactSectionTitle,
      baslikRengi: akordeonBaslikBizeUlasin,
      cocuk: Container(
        color: akordeonIcerikYuzeyi,
        padding: const EdgeInsets.fromLTRB(25, 20, 25, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              y.contactSectionNote,
              textAlign: isRtl ? TextAlign.right : TextAlign.left,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    height: 1.6,
                    fontSize: 15,
                  ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: () => _destekSayfasinaGit(context),
              icon: const Icon(Icons.open_in_browser_rounded, size: 20),
              label: Text(y.contactButtonLabel),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF2E6B34),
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
