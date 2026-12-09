import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:m_rekatsay/l10n/uygulama_yerellestirme.dart';

import '../../../uygulama/yerellestirme/dil_denetleyicisi.dart';
import 'ayarlar_bilesenleri.dart';

class AyarlarDilSeciciBar extends StatelessWidget {
  const AyarlarDilSeciciBar({super.key});

  @override
  Widget build(BuildContext context) {
    final y = UygulamaYerellestirme.of(context)!;
    final dilDenetleyicisi = DilSaglayici.maybeOf(context);
    final seciliDil = dilDenetleyicisi?.seciliDilKodu ?? 'tr';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        children: <Widget>[
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Flexible(
                  child: Text(
                    y.languageSelectionLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ),
                const SizedBox(width: 6),
                AyarYardimDugmesi(
                  metin: y.languageSelectionHelp,
                  baslik: y.languageSelectionLabel,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFEFE8DB),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFDCCEB8)),
            ),
            padding: const EdgeInsets.all(3),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                _DilButonu(
                  secili: seciliDil == 'tr',
                  etiket: 'TR',
                  onTap: () => dilDenetleyicisi?.dilSec(const Locale('tr')),
                ),
                const SizedBox(width: 3),
                _DilButonu(
                  secili: seciliDil == 'en',
                  etiket: 'EN',
                  onTap: () => dilDenetleyicisi?.dilSec(const Locale('en')),
                ),
                const SizedBox(width: 3),
                _ArapcaDilButonu(
                  secili: seciliDil == 'ar',
                  onTap: () => dilDenetleyicisi?.dilSec(const Locale('ar')),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DilButonu extends StatelessWidget {
  const _DilButonu({
    required this.secili,
    required this.etiket,
    required this.onTap,
  });

  final bool secili;
  final String etiket;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: secili ? const Color(0xFF1F3A5F) : Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            etiket,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: secili ? Colors.white : const Color(0xFF333333),
            ),
          ),
        ),
      ),
    );
  }
}

class _ArapcaDilButonu extends StatelessWidget {
  const _ArapcaDilButonu({
    required this.secili,
    required this.onTap,
  });

  final bool secili;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: secili ? const Color(0xFF1F3A5F) : Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          child: SvgPicture.asset(
            'img/ElArabiye.svg',
            height: 18,
            colorFilter: ColorFilter.mode(
              secili ? Colors.white : const Color(0xFF333333),
              BlendMode.srcIn,
            ),
          ),
        ),
      ),
    );
  }
}
