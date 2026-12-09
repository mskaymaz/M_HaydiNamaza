import 'dart:async';

import 'package:flutter/material.dart';
import 'package:m_rekatsay/l10n/uygulama_yerellestirme.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../uygulama/uygulama_yapilandirmasi.dart';
import '../../ortak/servisler/guncelleme_servisi.dart';
import 'ayarlar_bilesenleri.dart';
import 'ayarlar_ortak_bolum_karti.dart';

class AyarlarUygulamaBilgileriBolumu extends StatefulWidget {
  const AyarlarUygulamaBilgileriBolumu({super.key});

  @override
  State<AyarlarUygulamaBilgileriBolumu> createState() =>
      _AyarlarUygulamaBilgileriBolumuState();
}

class _AyarlarUygulamaBilgileriBolumuState
    extends State<AyarlarUygulamaBilgileriBolumu> {
  static const String _varsayilanSurumTarihi = '26.11.2026';

  final GuncellemeServisi _guncellemeServisi = GuncellemeServisi();
  String _mevcutSurum = '1.0.0';
  GuncellemeBilgisi? _guncelleme;
  bool _kontrolEdiliyor = true;

  @override
  void initState() {
    super.initState();
    unawaited(_surumVeGuncellemeYukle());
  }

  Future<void> _surumVeGuncellemeYukle() async {
    try {
      final info = await PackageInfo.fromPlatform();
      final guncelleme = await _guncellemeServisi.guncellemeKontrolEt();
      if (!mounted) return;
      setState(() {
        _mevcutSurum = info.version;
        _guncelleme = guncelleme;
        _kontrolEdiliyor = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _kontrolEdiliyor = false);
    }
  }

  Future<void> _baglantiAc(BuildContext context, Uri url) async {
    final y = UygulamaYerellestirme.of(context)!;
    final acildi = await launchUrl(url, mode: LaunchMode.externalApplication);
    if (!acildi && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(y.linkOpenError)),
      );
    }
  }

  Future<void> _uygulamaSayfasinaGit(BuildContext context) async {
    final dilKodu = Localizations.localeOf(context).languageCode;
    final url = UygulamaYapilandirmasi.dilliWebBaglantisi(
      UygulamaYapilandirmasi.uygulamaBilgisiWebTabanBaglantisi,
      dilKodu,
    );
    await _baglantiAc(context, url);
  }

  @override
  Widget build(BuildContext context) {
    final y = UygulamaYerellestirme.of(context)!;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final String gosterilenTarih =
        (_guncelleme?.updatedAt.isNotEmpty ?? false)
            ? _guncelleme!.updatedAt
            : _varsayilanSurumTarihi;

    return AyarlarOrtakBolumKarti(
      baslik: y.appInfoAndUpdateTitle,
      baslikRengi: akordeonBaslikUygulamaBilgi,
      cocuk: Container(
        color: akordeonIcerikYuzeyi,
        padding: const EdgeInsets.fromLTRB(25, 20, 25, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFEFE8DB),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFDCCEB8)),
              ),
              child: Row(
                children: <Widget>[
                  const Icon(
                    Icons.verified_outlined,
                    size: 18,
                    color: Color(0xFF4A3B5C),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'RekatSay v$_mevcutSurum • $gosterilenTarih',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF33293F),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (_kontrolEdiliyor)
              Text(
                y.checkingUpdateMessage,
                textAlign: isRtl ? TextAlign.right : TextAlign.left,
                style: Theme.of(context).textTheme.bodyMedium,
              )
            else if (_guncelleme != null) ...<Widget>[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCFCE7),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF16A34A)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      '${y.updateAvailableMessage}: v${_guncelleme!.version}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF14532D),
                      ),
                    ),
                    if (_guncelleme!.notes.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 4),
                      Text(
                        _guncelleme!.notes,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF166534),
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    FilledButton.icon(
                      onPressed: () {
                        final uri = Uri.tryParse(_guncelleme!.url);
                        if (uri != null) {
                          _baglantiAc(context, uri);
                        }
                      },
                      icon: const Icon(Icons.download_rounded, size: 20),
                      label: Text(y.downloadUpdateAction),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF15803D),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ] else
              Text(
                y.updateUpToDateMessage,
                textAlign: isRtl ? TextAlign.right : TextAlign.left,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF2E7D32),
                    ),
              ),
            const SizedBox(height: 14),
            Text(
              y.appInfoAndUpdateNote,
              textAlign: isRtl ? TextAlign.right : TextAlign.left,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    height: 1.6,
                    fontSize: 15,
                  ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: () => _uygulamaSayfasinaGit(context),
              icon: const Icon(Icons.info_outline_rounded, size: 20),
              label: Text(y.appInfoButtonLabel),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF6C4F85),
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
