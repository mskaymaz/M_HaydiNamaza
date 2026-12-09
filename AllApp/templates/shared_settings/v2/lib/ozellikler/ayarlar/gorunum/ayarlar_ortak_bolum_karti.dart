import 'package:flutter/material.dart';
import 'package:m_rekatsay/l10n/uygulama_yerellestirme.dart';

import 'ayarlar_bilesenleri.dart';

class AyarlarOrtakBolumKarti extends StatelessWidget {
  const AyarlarOrtakBolumKarti({
    super.key,
    required this.baslik,
    required this.baslikRengi,
    required this.cocuk,
    this.yardimMetni,
    this.baslangictaAcik = false,
    this.acilirDenetleyici,
    this.acilmaDurumuDegisti,
    this.animasyonStili,
  });

  final String baslik;
  final Color baslikRengi;
  final Widget cocuk;
  final String? yardimMetni;
  final bool baslangictaAcik;
  final ExpansibleController? acilirDenetleyici;
  final ValueChanged<bool>? acilmaDurumuDegisti;
  final AnimationStyle? animasyonStili;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ListTileTheme.merge(
          dense: true,
          minVerticalPadding: 0,
          visualDensity: const VisualDensity(horizontal: 0, vertical: -4),
          child: ExpansionTile(
            controller: acilirDenetleyici,
            dense: true,
            maintainState: true,
            initiallyExpanded: baslangictaAcik,
            expansionAnimationStyle: animasyonStili,
            collapsedBackgroundColor: baslikRengi,
            backgroundColor: baslikRengi,
            tilePadding: const EdgeInsets.only(right: 20),
            childrenPadding: EdgeInsets.zero,
            onExpansionChanged: acilmaDurumuDegisti,
            title: SizedBox(
              height: arayuzAyarlarBaslikSatiriYuksekligi,
              child: Stack(
                children: <Widget>[
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: 20,
                        end: 34,
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          baslik,
                          maxLines: 1,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                      ),
                    ),
                  ),
                  if ((yardimMetni ?? '').trim().isNotEmpty)
                    Positioned.directional(
                      textDirection: Directionality.of(context),
                      end: -4,
                      top: 2,
                      child: SizedBox(
                        width: 30,
                        height: 30,
                        child: Center(
                          child: AciklamaDugmesi(
                            metin: yardimMetni!,
                            tooltip:
                                UygulamaYerellestirme.of(context)?.helpTooltip ??
                                'Yardım',
                            iconData: Icons.info_outline_rounded,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            children: <Widget>[
              Container(
                color: akordeonIcerikYuzeyi,
                width: double.infinity,
                child: cocuk,
              ),
            ],
          ),
        ),
      ),
    );
  }
}


