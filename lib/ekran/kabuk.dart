// by-code yuEZ
// Alttaki yuvarlak menü ve sekmeler. Renk, dokunulan sekmeye doğru esneyerek kayar.
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import '../arac.dart';
import '../oturum.dart';
import '../parca/alan.dart';
import '../parca/ikon.dart';
import '../parca/kabartma.dart';
import '../parca/parca.dart';
import '../parca/sayfa.dart';
import '../tema.dart';
import 'adaylar.dart';
import 'ana.dart';
import 'surecim.dart';
import 'yolculuk.dart';
import 'arama.dart';
import 'bildirimler.dart';
import 'firmalar.dart';
import 'formlar.dart';
import 'guvenlik.dart';
import 'havuz.dart';
import 'hesap.dart';
import 'mesajlar.dart';
import 'profil.dart';
import 'talepler.dart';
import 'yazilar.dart';

final sekme = ValueNotifier<String>('ana');

class Kabuk extends StatefulWidget {
  const Kabuk({super.key, required this.gir});
  final Animation<double> gir;
  @override
  State<Kabuk> createState() => _KabukState();
}

class _KabukState extends State<Kabuk> with TickerProviderStateMixin, WidgetsBindingObserver {
  late final _kay = AnimationController(vsync: this, duration: const Duration(milliseconds: 420), value: 1);
  late final List<(String, String, String, Widget Function())> _sekmeler = switch (oturum.rol) {
    'personel' => [('ana', 'surec', 'Sürecim', () => const Surecim()), ('belgeler', 'dosya', 'Belgeler', () => const Belgelerim()), ('mesajlar', 'mesajlar', 'Mesajlar', () => const Mesajlar()), ('yolculuk', 'ucak', 'Yolculuk', () => const Yolculuk()), ('hesap', 'kisi', 'Hesap', () => const Hesap())],
    'yonetici' => [('ana', 'genel', 'Ana Sayfa', () => const YoneticiAna()), ('profil', 'dosya', 'Özgeçmişim', () => const Profil()), ('hesap', 'kisi', 'Hesap', () => const Hesap())],
    'seo' => [('ana', 'dosya', 'Rehber yazıları', () => const Yazilar()), ('metinler', 'seo', 'Site metinleri', () => const Metinler()), ('hesap', 'kisi', 'Hesap', () => const Hesap())],
    _ => [('ana', 'genel', 'Ana Sayfa', () => Ana(gir: widget.gir)), ('adaylar', 'adaylar', 'Adaylar', () => const Adaylar()), ('ekle', 'arti', 'Ekle', () => const SizedBox()), ('mesajlar', 'mesajlar', 'Mesajlar', () => const Mesajlar()), ('hesap', 'kisi', 'Hesap', () => const Hesap())],
  };
  final _acilan = <String>{};
  int _once = 0, _simdi = 0;

  @override
  void initState() {
    super.initState();
    sekme.value = 'ana';
    sekme.addListener(_degis);
    oturum.addListener(_haberVer);
    WidgetsBinding.instance.addObserver(this);
  }
  @override
  void dispose() { sekme.removeListener(_degis); oturum.removeListener(_haberVer); WidgetsBinding.instance.removeObserver(this); _kay.dispose(); super.dispose(); }
  @override
  void didChangeAppLifecycleState(AppLifecycleState s) { if (s == AppLifecycleState.resumed) { oturum.say(); yenileHepsi(); } }

  void _degis() {
    odakBirak();
    final i = _sekmeler.indexWhere((s) => s.$1 == sekme.value);
    if (i < 0 || i == _simdi) return;
    titre();
    _once = _simdi; _simdi = i;
    _kay.forward(from: 0).then((_) { if (mounted) setState(() {}); });
    setState(() {});
  }
  void _haberVer() {
    final b = oturum.yeni;
    if (b == null || !mounted) return;
    oturum.yeni = null;
    haber(c('${b['olay']}'), gelen: true, alt: b['ad'] ?? b['ek'], simge: bildirimSimgesi('${b['olay']}'), basinca: () => bildirimeGit(b));
    yenileHepsi();
  }

  @override
  Widget build(BuildContext context) {
    if (oturum.ben == null) return const SizedBox();
    if (oturum.ben!['kurulum'] == true) return const Guvenlik(zorunlu: true);
    final pay = MediaQuery.paddingOf(context);
    _acilan.add(_sekmeler[_simdi].$1);
    return PopScope(
      canPop: _simdi == 0, onPopInvokedWithResult: (oldu, _) { if (!oldu) sekme.value = 'ana'; },
      child: ColoredBox(color: kum, child: Stack(children: [
        for (final (i, s) in _sekmeler.indexed) if (_acilan.contains(s.$1)) Positioned.fill(child: Offstage(offstage: i != _simdi && !(i == _once && _kay.isAnimating), child: TickerMode(enabled: i == _simdi, child: AnimatedBuilder(
          animation: _kay,
          // Üstte kalan ekran solar ya da belirir, alttaki yerinde durur: koyu üst alan hiç kopmaz
          builder: (_, cocuk) { final t = Curves.easeInOut.transform((_kay.value * 1.5).clamp(0, 1)); return IgnorePointer(ignoring: i != _simdi, child: Opacity(opacity: i == _simdi && _simdi > _once ? t : i == _once && _once > _simdi ? 1 - t : 1, child: cocuk)); },
          child: KeyedSubtree(key: PageStorageKey(s.$1), child: s.$4()),
        )))),
        Positioned(left: 0, right: 0, bottom: 0, height: (pay.bottom > 0 ? pay.bottom : 8) + 98, child: const IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x00AFCDB5), Color(0xFFAFCDB5)], stops: [0, .24]))))),
        Positioned(left: 18, right: 18, bottom: (pay.bottom > 0 ? pay.bottom : 8) + 6, child: AnimatedBuilder(animation: widget.gir, builder: (_, cocuk) => Transform.translate(offset: Offset(0, 130 * (1 - egri.transform(((widget.gir.value - .5) * 2).clamp(0, 1)))), child: cocuk), child: Material(type: MaterialType.transparency, child: _menu()))),
      ])),
    );
  }

  // Seçili sekme adıyla birlikte yeşil hapın içinde durur, diğerleri yalnız simgedir
  Widget _menu() => Center(heightFactor: 1, child: Container(
        height: 64, constraints: const BoxConstraints(maxWidth: 460), decoration: const Kabartma.cam(),
        child: LayoutBuilder(builder: (context, k) {
          final n = _sekmeler.length, ic = k.maxWidth - 16, dik = ic < 300, pay = dik ? 50.0 : 62.0, olcek = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.1);
          final adEn = [for (final s in _sekmeler) (TextPainter(text: TextSpan(text: c(s.$3), style: tip(15, w6)), textDirection: TextDirection.ltr, textScaler: olcek)..layout()).width + 1];
          final hap = [for (final e in adEn) min(e + pay, ic - (n - 1) * (dik ? 37.0 : 42.0))];
          (double, double) yer(int secili, int i) { final dar = (ic - hap[secili]) / (n - 1), x = 8 + i * dar + (i > secili ? hap[secili] - dar : 0); return (x, i == secili ? hap[secili] : dar); }
          return AnimatedBuilder(animation: _kay, builder: (_, _) {
            // Önde giden kenar hızlı, arkadaki yavaştır; aradaki fark rengi sıvı gibi uzatır
            final hizli = Curves.easeOutCubic.transform((_kay.value * 1.45).clamp(0, 1)), yavas = Curves.easeInOutCubic.transform(_kay.value), t = egri.transform(_kay.value);
            final (a, ae) = yer(_once, _once);
            final (b, be) = yer(_simdi, _simdi);
            final saga = b > a;
            final sol = lerpDouble(a, b, saga ? yavas : hizli)!, sag = lerpDouble(a + ae, b + be, saga ? hizli : yavas)!;
            return Stack(children: [
              Positioned(left: sol, width: max(48, sag - sol), top: 8, bottom: 8, child: DecoratedBox(decoration: Kabartma.renk(yesil))),
              for (final (i, s) in _sekmeler.indexed) () {
                final (x0, e0) = yer(_once, i);
                final (x1, e1) = yer(_simdi, i);
                final secim = i == _simdi ? t : i == _once ? 1 - t : 0.0;
                return Positioned(left: lerpDouble(x0, x1, t), width: lerpDouble(e0, e1, t), top: 0, bottom: 0, child: s.$1 == 'ekle'
                    ? Center(child: Yuvarlak('arti', etiket: c('Ekle'), zemin: yesil, boy: dik ? 38 : 44, basinca: () { titre(); ekleAc(); }))
                    : Dokun(etiket: s.$1 == 'mesajlar' && oturum.mesaj > 0 ? '${c(s.$3)}, ${oturum.mesaj}' : c(s.$3), secili: i == _simdi, kucul: .92, basinca: () => i == _simdi ? basaDon.value++ : sekme.value = s.$1, child: ListenableBuilder(listenable: oturum, builder: (_, _) => Center(child: ClipRect(clipper: const _Bol(), child: Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
                        Stack(clipBehavior: Clip.none, children: [
                          Ikon(s.$2, boy: 24, renk: Color.lerp(const Color(0xFF465249), Colors.white, secim)!),
                          if (s.$1 == 'mesajlar' && oturum.mesaj > 0) Positioned(right: -10, top: -9, child: Sayi(oturum.mesaj)),
                        ]),
                        if (secim > 0) ClipRect(child: Align(alignment: Alignment.centerLeft, widthFactor: secim, child: Opacity(opacity: (secim * 2 - 1).clamp(0, 1), child: Padding(padding: const EdgeInsets.only(left: 9), child: SizedBox(width: hap[i] - pay + 1, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(c(s.$3), maxLines: 1, textScaler: olcek, style: tip(15, w6, Colors.white)))))))),
                      ]))))));
              }(),
            ]);
          });
        }),
      ));
}

// Hareket sırasında taşan yazı kesilir, sayaç rozeti kesilmez
class _Bol extends CustomClipper<Rect> {
  const _Bol();
  @override
  Rect getClip(Size s) => Rect.fromLTRB(-14, -14, s.width + 14, s.height + 14);
  @override
  bool shouldReclip(_Bol o) => false;
}

// Ortadaki artı: role göre eklenebilecekler
void ekleAc() {
  final l = <(String, String, VoidCallback, bool)>[
    if (['admin', 'acenta'].contains(oturum.rol)) ('adaylar', c('Yeni aday'), yeniAday, false),
    if (['admin', 'otel'].contains(oturum.rol)) ('talepler', c('Yeni talep'), talepFormu, false),
    if (['admin', 'otel'].contains(oturum.rol)) ('arama', c('Yeni yönetici araması'), aramaFormu, false),
    if (oturum.admin) ('kisi', c('Yeni yönetici adayı'), havuzFormu, false),
    if (oturum.admin) ('firmalar', c('Yeni firma'), yeniFirma, false),
  ];
  l.length == 1 ? l.first.$3() : menuAc(c('Ne eklemek istersiniz?'), l);
}

// Yüz ve zil: her ana ekranın üst çubuğu
Widget benim() => Dokun(etiket: c('Hesap'), kucul: .92, basinca: () => sekme.value = 'hesap', child: ListenableBuilder(listenable: oturum, builder: (_, _) => Yuz.k(oturum.ben ?? const {}, boy: 48, halka: true)));
Widget zil() => ListenableBuilder(listenable: oturum, builder: (_, _) => Yuvarlak('zil', etiket: c('Bildirimler'), zemin: gece, sayi: oturum.bildirim, basinca: () => git(const Bildirimler())));
