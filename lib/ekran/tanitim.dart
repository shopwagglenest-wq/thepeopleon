// by-code yuEZ
// İlk açılıştaki üç tanıtım ekranı. Yana kayar, her ekranın çizimi parça parça gelir, sonra giriş ekranı açılır.
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import '../arac.dart';
import '../parca/dalga.dart';
import '../parca/firca.dart';
import '../parca/ikon.dart';
import '../parca/kabartma.dart';
import '../parca/logo.dart';
import '../parca/parca.dart';
import '../tema.dart';

const _soz = [
  ('Yurt dışından [[personel]] buluyoruz', '8\'den fazla ülkeden, ön elemesi yapılmış çalışanlar.'),
  ('Otellere [[yönetici]] buluyoruz', 'CV\'nizi bir kez doldurun, size uygun oteli biz bulalım.'),
  ('Sürecinizi [[telefondan]] takip edin', 'Başvuru, belge, vize ve uçuş tek ekranda.'),
];
// portre, soldan ve üstten yüzde, çap yüzdesi
const _ekip = [(0, 33.0, 28.0, 34.0), (1, 3.0, 9.0, 25.0), (2, 72.0, 7.0, 25.0), (3, 0.0, 57.0, 26.0), (4, 74.0, 55.0, 26.0), (5, 41.0, 0.0, 19.0), (6, 38.0, 74.0, 21.0)];
const _adim = ['Başvuru Alındı', 'Evrak Toplama', 'Vize Başvurusu', 'Uçuş / İşe Başlama'];

class Tanitim extends StatefulWidget {
  const Tanitim({super.key, required this.bitti, required this.dilDugmesi});
  final VoidCallback bitti;
  final Widget dilDugmesi;
  @override
  State<Tanitim> createState() => _TanitimState();
}

class _TanitimState extends State<Tanitim> with SingleTickerProviderStateMixin {
  late final _gel = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..forward();
  final _sayfa = PageController();
  int _no = 0;
  bool _cikiyor = false;
  bool get _son => _no == _soz.length - 1;
  @override
  void didChangeDependencies() { super.didChangeDependencies(); precacheImage(const AssetImage('assets/resim/kisiler.webp'), context); }
  @override
  void dispose() { _gel.dispose(); _sayfa.dispose(); super.dispose(); }

  Future<void> _cik() async {
    if (_cikiyor) return;
    setState(() => _cikiyor = true);
    await _gel.animateBack(0, duration: const Duration(milliseconds: 620));
    if (mounted) widget.bitti();
  }
  void _ileri() { if (_son) { _cik(); } else { _sayfa.nextPage(duration: const Duration(milliseconds: 620), curve: egri); } }
  double get _yer => _sayfa.hasClients && _sayfa.position.haveDimensions ? _sayfa.page! : _no.toDouble();

  @override
  Widget build(BuildContext context) {
    final g = MediaQuery.sizeOf(context), pay = MediaQuery.paddingOf(context), kisa = g.height < 700, mini = g.height < 620, sinir = pay.top + (g.height - pay.vertical) * (mini ? .47 : kisa ? .52 : .56);
    final olcek = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.15);
    // Üç ekranda da yazı aynı yerde başlar, yer en uzun başlığa göre ayrılır
    final boy = mini ? 23.0 : kisa ? 27.0 : 32.0, yer = [for (final (b, _) in _soz) Baslik(c(b), boy, olcek: olcek).yukseklik].reduce(max);
    return PopScope(
      canPop: _no == 0, onPopInvokedWithResult: (oldu, _) { if (!oldu) _sayfa.previousPage(duration: const Duration(milliseconds: 500), curve: egri); },
      child: Material(type: MaterialType.transparency, child: AnimatedBuilder(animation: _gel, builder: (_, cocuk) => Opacity(opacity: _cikiyor ? 1 : (_gel.value * 5).clamp(0, 1), child: cocuk), child: Stack(children: [
        Positioned.fill(child: RepaintBoundary(child: CustomPaint(painter: _Zemin(_gel, _sayfa, () => _yer, sinir)))),
        AnimatedBuilder(animation: _gel, builder: (_, cocuk) => Opacity(opacity: ((_gel.value - .35) / .4).clamp(0, 1), child: cocuk), child: Stack(children: [
          PageView.builder(controller: _sayfa, itemCount: _soz.length, onPageChanged: (i) { titre(); setState(() => _no = i); }, itemBuilder: (_, i) {
            final acik = i == _no && !_cikiyor;
            return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              SizedBox(height: sinir, child: Padding(padding: EdgeInsets.fromLTRB(26, pay.top + 62, 26, 26), child: ExcludeSemantics(child: FittedBox(fit: BoxFit.scaleDown, child: [_Ekip(acik), _Ozluk(acik), _Adimlar(acik)][i])))),
              Padding(padding: EdgeInsets.fromLTRB(kenar + 4, mini ? 10 : kisa ? 16 : 26, kenar + 4, 0), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _Cik(acik: acik, sira: 1, child: SizedBox(height: yer, child: Align(alignment: Alignment.topLeft, child: Firca(c(_soz[i].$1), boy: boy, renk: yazi, iz: _izRengi)))),
                SizedBox(height: mini ? 5 : 10),
                _Cik(acik: acik, sira: 3, child: Text(c(_soz[i].$2), maxLines: mini ? 2 : 3, overflow: TextOverflow.ellipsis, style: tip(mini ? 14.5 : 16, w5, yaziAcik, mini ? 1.3 : 1.4))),
              ])),
            ]);
          }),
          Positioned(left: kenar, top: pay.top + 14, child: const IgnorePointer(child: Logo(en: 116))),
          Positioned(right: kenar, top: pay.top + 10, child: widget.dilDugmesi),
          Positioned(left: kenar, right: kenar, bottom: pay.bottom + 14, child: Column(children: [
            SizedBox(height: 48, child: Row(children: [
              Semantics(label: '${_no + 1} / ${_soz.length}', child: Row(children: [for (var i = 0; i < _soz.length; i++) AnimatedContainer(duration: const Duration(milliseconds: 380), curve: egri, width: i == _no ? 28 : 8, height: 8, margin: const EdgeInsets.only(right: 7), decoration: BoxDecoration(color: i == _no ? koyuYesil : koyuYesil.withValues(alpha: .28), borderRadius: BorderRadius.circular(8)))])),
              const Spacer(),
              IgnorePointer(ignoring: _son, child: AnimatedOpacity(opacity: _son ? 0 : 1, duration: const Duration(milliseconds: 220), child: Dokun(basinca: _son ? null : _cik, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12), child: Text(c('Geç'), style: tip(16, w6, koyuYesil)))))),
            ])),
            const SizedBox(height: 4),
            Dugme(c(_son ? 'Başlayalım' : 'Devam'), boy: 56, is_: _ileri),
          ])),
        ])),
      ]))),
    );
  }
}
const _izRengi = Color(0xFFBCD6C0);

// Parçalar ekran açılınca sırayla yükselip yerine oturur, ekran geçince toplanır
class _Cik extends StatelessWidget {
  const _Cik({required this.acik, required this.sira, required this.child});
  final bool acik;
  final int sira;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final gecikme = 120 + sira * 80, sure = gecikme + 620;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: acik ? 1 : 0), duration: Duration(milliseconds: acik ? sure : 260),
      builder: (_, v, cocuk) {
        final t = acik ? ((v * sure - gecikme) / 620).clamp(0.0, 1.0) : v, y = const Cubic(.3, 1.35, .5, 1).transform(t);
        return Opacity(opacity: (t * 1.8).clamp(0, 1), child: Transform.translate(offset: Offset(0, 36 * (1 - y)), child: Transform.scale(scale: .84 + .16 * y, child: cocuk)));
      }, child: child,
    );
  }
}

class _Portre extends StatelessWidget {
  const _Portre(this.no, this.cap);
  final int no;
  final double cap;
  @override
  Widget build(BuildContext context) => Container(
        width: cap, height: cap, padding: const EdgeInsets.all(3.5), decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFFBF8F2), boxShadow: [BoxShadow(color: Color(0x59101612), blurRadius: 22, offset: Offset(0, 11))]),
        child: ClipOval(child: OverflowBox(maxWidth: (cap - 7) * 4, maxHeight: (cap - 7) * 2, minWidth: (cap - 7) * 4, minHeight: (cap - 7) * 2, alignment: Alignment(no % 4 / 3 * 2 - 1, no > 3 ? 1 : -1), child: Image.asset('assets/resim/kisiler.webp', width: (cap - 7) * 4, height: (cap - 7) * 2, fit: BoxFit.fill, filterQuality: FilterQuality.medium))),
      );
}

class _Ekip extends StatelessWidget {
  const _Ekip(this.acik);
  final bool acik;
  @override
  Widget build(BuildContext context) => SizedBox(width: 352, height: 318, child: Stack(clipBehavior: Clip.none, children: [
        for (final (i, (no, x, y, d)) in _ekip.indexed) Positioned(left: 352 * x / 100, top: 318 * y / 100, child: _Cik(acik: acik, sira: i, child: ValueListenableBuilder(
          valueListenable: DalgaSaati.an, builder: (_, z, cocuk) => Transform.translate(offset: Offset(2.5 * sin(z * .7 + i * 2.1), 5 * sin(z * 1.05 + i * 1.3)), child: cocuk), child: _Portre(no, 352 * d / 100),
        ))),
      ]));
}

class _Ozluk extends StatelessWidget {
  const _Ozluk(this.acik);
  final bool acik;
  @override
  Widget build(BuildContext context) => SizedBox(width: 316, height: 306, child: Stack(clipBehavior: Clip.none, alignment: Alignment.topCenter, children: [
        _Cik(acik: acik, sira: 0, child: Container(
          width: 262, height: 280, padding: const EdgeInsets.fromLTRB(24, 20, 24, 0), decoration: Kabartma.kart(r: 28),
          child: Column(children: [
            const _Portre(7, 108), const SizedBox(height: 11),
            FittedBox(fit: BoxFit.scaleDown, child: Text(c('Otel Müdürü'), style: tip(19, w7))), const SizedBox(height: 2),
            FittedBox(fit: BoxFit.scaleDown, child: Text(c('12 yıl deneyim'), style: tip(15, w5, yaziAcik))), const SizedBox(height: 14),
            // CV satırları soldan sağa dolar
            for (final (i, en) in const [1.0, .86, .6].indexed) Align(alignment: Alignment.centerLeft, child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: acik ? 1 : 0), duration: Duration(milliseconds: acik ? 1000 + i * 260 : 200), curve: Interval(acik ? .45 : 0, 1, curve: egri),
              builder: (_, t, _) => Container(width: 214 * en * t, height: 8, margin: const EdgeInsets.only(bottom: 9), decoration: BoxDecoration(color: soluk, borderRadius: BorderRadius.circular(8))),
            )),
          ]),
        )),
        Positioned(right: 0, bottom: 0, child: _Cik(acik: acik, sira: 8, child: Container(
          height: 48, padding: const EdgeInsets.fromLTRB(9, 0, 18, 0), decoration: Kabartma.renk(yesil),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 31, height: 31, alignment: Alignment.center, decoration: const Kabartma.nane(), child: acik ? const TikCiz(boy: 17, renk: koyuYesil, bekle: .75) : const SizedBox()), const SizedBox(width: 9),
            Text(c('Uygun otel bulundu'), style: tip(15, w6, Colors.white)),
          ]),
        ))),
      ]));
}

class _Adimlar extends StatelessWidget {
  const _Adimlar(this.acik);
  final bool acik;
  @override
  Widget build(BuildContext context) => SizedBox(width: 312, child: Column(mainAxisSize: MainAxisSize.min, children: [
        for (final (i, a) in _adim.indexed) Padding(padding: EdgeInsets.only(bottom: i < 3 ? 11 : 0), child: _Cik(acik: acik, sira: i * 2, child: Container(
          height: 62, padding: const EdgeInsets.symmetric(horizontal: 13), decoration: Kabartma.kart(r: 23),
          child: Row(children: [
            Container(width: 38, height: 38, alignment: Alignment.center, decoration: Kabartma.adim(i < 3 ? 'bitti' : 'simdi'), child: i == 3 ? const Ikon('ucak', boy: 20, renk: sariKoyu) : acik ? TikCiz(boy: 20, renk: Colors.white, bekle: (.3 + i * .16).clamp(0, .8)) : const SizedBox()),
            const SizedBox(width: 14),
            Expanded(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(c(a), style: tip(16.5, w6)))),
          ]),
        ))),
      ]));
}

// Açılışın düz rengi yukarı çekilir, altından açık sayfa gelir. Sayfa kaydıkça köşe dalgası biçim değiştirir.
class _Zemin extends CustomPainter {
  _Zemin(this.gel, this.sayfa, this.yer, this.sinir) : super(repaint: Listenable.merge([gel, sayfa, DalgaSaati.an]));
  final Animation<double> gel;
  final PageController sayfa;
  final double Function() yer;
  final double sinir;
  @override
  void paint(Canvas t, Size s) {
    final k = egri.transform(gel.value), z = DalgaSaati.an.value, p = yer(), e = p <= 1 ? p : 2 - p;
    zeminCiz(t, s, z, gir: k);
    t..save()..clipPath(koyuAlan(s, lerpDouble(s.height + 60, sinir + 8 * sin(p * pi / 2), k)!, z, dalga: 24))..drawRect(Offset.zero & s, Paint()..color = Color.lerp(acilisRengi, gece, Curves.easeOut.transform((gel.value * 1.8).clamp(0, 1)))!);
    koseDalgasi(t, s, z, k: k, uye: e.clamp(0, 1), boy: 150);
    t.restore();
  }
  @override
  bool shouldRepaint(_Zemin o) => o.sinir != sinir;
}
