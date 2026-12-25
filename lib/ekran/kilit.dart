// by-code yuEZ
// Kilit açıksa uygulama yüz tanımayla açılır. Bu ekran her şeyin üstünde durur, açılınca koyu alan ana sayfanın başlığına dönüşür.
import 'dart:math';
import 'dart:ui' show lerpDouble;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../arac.dart';
import '../biyo.dart';
import '../oturum.dart';
import '../parca/dalga.dart';
import '../parca/firca.dart';
import '../parca/kabartma.dart';
import '../parca/logo.dart';
import '../parca/parca.dart';
import '../tema.dart';

class KilitEkrani extends StatefulWidget {
  const KilitEkrani({super.key});
  @override
  State<KilitEkrani> createState() => _KilitState();
}

class _KilitState extends State<KilitEkrani> with TickerProviderStateMixin {
  late final _cik = AnimationController(vsync: this, duration: const Duration(milliseconds: 640));
  late final _tara = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
  late final _tamam = AnimationController(vsync: this, duration: const Duration(milliseconds: 460));
  bool _olmadi = false; // yüz okunamadıysa altta seçenekler belirir
  @override
  void initState() { super.initState(); WidgetsBinding.instance.addPostFrameCallback((_) => _sor()); }
  @override
  void dispose() { _cik.dispose(); _tara.dispose(); _tamam.dispose(); super.dispose(); }
  Future<void> _sor() async {
    if (_tamam.value > 0 || _tara.isAnimating) return;
    if (_olmadi) setState(() => _olmadi = false);
    if (!MediaQuery.disableAnimationsOf(context)) _tara.repeat();
    final oldu = await Biyo.sor();
    if (!mounted) return;
    _tara..stop()..value = 0;
    if (!oldu) { setState(() => _olmadi = true); return; }
    titre();
    await _tamam.forward();
    await Future<void>.delayed(const Duration(milliseconds: 180)); // tik görülsün
    if (!mounted) return;
    await _cik.forward();
    oturum.kilidiAc();
  }
  @override
  Widget build(BuildContext context) {
    final b = oturum.ben!, pay = MediaQuery.paddingOf(context), g = MediaQuery.sizeOf(context), koyu = g.height * .7, yuz = (g.height * .15).clamp(84.0, 136.0), cerceve = yuz * 1.42;
    return AnnotatedRegion<SystemUiOverlayStyle>(value: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent), child: AnimatedBuilder(
      animation: _cik,
      builder: (_, cocuk) => IgnorePointer(ignoring: _cik.value > 0, child: Opacity(opacity: 1 - ((_cik.value - .6) / .4).clamp(0.0, 1.0), child: Material(color: Colors.transparent, child: Stack(fit: StackFit.expand, children: [
        const Zemin(),
        CustomPaint(painter: _Koyu(lerpDouble(koyu, pay.top + 190, egri.transform(_cik.value))!)),
        Opacity(opacity: (1 - _cik.value * 2.6).clamp(0.0, 1.0), child: cocuk),
      ])))),
      child: Stack(children: [
        Positioned(left: kenar, top: pay.top + 14, child: const Logo(en: 116)),
        Positioned(left: kenar, right: kenar, top: pay.top + 56, height: koyu - pay.top - 56 - 34, child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          SizedBox.square(dimension: cerceve, child: Stack(alignment: Alignment.center, children: [
            Yuz.k(b, boy: yuz),
            Positioned.fill(child: CustomPaint(painter: _Cerceve(_tara, _tamam))),
            Positioned(right: cerceve * .14, bottom: cerceve * .14, child: ScaleTransition(scale: CurvedAnimation(parent: _tamam, curve: const Interval(.3, 1, curve: Curves.easeOutBack)), child: Container(width: yuz * .32, height: yuz * .32, alignment: Alignment.center, decoration: const Kabartma.beyaz(),
                child: AnimatedBuilder(animation: _tamam, builder: (_, _) => _tamam.value > .3 ? TikCiz(boy: yuz * .17) : const SizedBox())))),
          ])),
          SizedBox(height: g.height < 700 ? 14 : 26),
          Firca(c('Merhaba {ad}', {'ad': '[[${'${b['ad']}'.split(' ').first}]]'}), boy: g.height < 700 ? 27 : 32, ortada: true),
          Padding(padding: const EdgeInsets.only(top: 9), child: Text(c('Kaldığınız yerden devam edin.'), textAlign: TextAlign.center, style: tip(15.5, FontWeight.w400, const Color(0xFFE3EAE4)))),
        ])),
        Positioned(left: kenar, right: kenar, bottom: pay.bottom + 14, child: IgnorePointer(ignoring: !_olmadi, child: AnimatedSlide(offset: Offset(0, _olmadi ? 0 : .2), duration: const Duration(milliseconds: 360), curve: egri, child: AnimatedOpacity(opacity: _olmadi ? 1 : 0, duration: const Duration(milliseconds: 260), child: Column(children: [
          Dugme(c('Tekrar dene'), simge: 'yuz', is_: _sor),
          const SizedBox(height: 6),
          Dokun(basinca: oturum.cik, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13), child: Text(c('Şifreyle gir'), style: tip(15.5, w6, koyuYesil)))),
        ]))))),
      ]),
    ));
  }
}

class _Koyu extends CustomPainter {
  _Koyu(this.alt) : super(repaint: DalgaSaati.an);
  final double alt;
  @override
  void paint(Canvas t, Size s) {
    final z = DalgaSaati.an.value;
    t..save()..clipPath(koyuAlan(s, alt, z, dalga: 24))..drawRect(Rect.fromLTWH(0, -200, s.width, s.height + 200), Paint()..color = gece);
    koseDalgasi(t, s, z);
    t.restore();
  }
  @override
  bool shouldRepaint(_Koyu o) => o.alt != alt;
}

// Yüzün çevresindeki dört köşe. Okurken içinden ışık geçer, tanıyınca köşeler uzayıp halka olur.
class _Cerceve extends CustomPainter {
  _Cerceve(this.tara, this.tamam) : super(repaint: Listenable.merge([tara, tamam]));
  final Animation<double> tara, tamam;
  @override
  void paint(Canvas t, Size s) {
    final k = Curves.easeInOutCubic.transform(tamam.value), kutu = (Offset.zero & s).deflate(3 + s.width * .045 * k), r = lerpDouble(s.width * .26, kutu.width / 2, k)!;
    final yol = Path()..moveTo(kutu.center.dx, kutu.top)..lineTo(kutu.right - r, kutu.top)..arcToPoint(Offset(kutu.right, kutu.top + r), radius: Radius.circular(r))..lineTo(kutu.right, kutu.bottom - r)..arcToPoint(Offset(kutu.right - r, kutu.bottom), radius: Radius.circular(r))
      ..lineTo(kutu.left + r, kutu.bottom)..arcToPoint(Offset(kutu.left, kutu.bottom - r), radius: Radius.circular(r))..lineTo(kutu.left, kutu.top + r)..arcToPoint(Offset(kutu.left + r, kutu.top), radius: Radius.circular(r))..close();
    final o = yol.computeMetrics().first, yari = o.length * lerpDouble(.062, .126, k)!;
    final kalem = Paint()..style = PaintingStyle.stroke..strokeWidth = 4..strokeCap = StrokeCap.round..color = acik;
    for (var i = 0; i < 4; i++) { final m = o.length * (2 * i + 1) / 8; t.drawPath(o.extractPath(max(0, m - yari), min(o.length, m + yari)), kalem); }
    if (tara.value <= 0) return;
    final y = s.height * (.5 - .36 * cos(tara.value * 2 * pi)), en = s.width * .36, orta_ = s.width / 2;
    t.drawLine(Offset(orta_ - en, y), Offset(orta_ + en, y), Paint()..strokeWidth = 3..strokeCap = StrokeCap.round..shader = const LinearGradient(colors: [Color(0x00FFFFFF), Colors.white, Color(0x00FFFFFF)]).createShader(Rect.fromLTRB(orta_ - en, y - 2, orta_ + en, y + 2)));
  }
  @override
  bool shouldRepaint(_Cerceve o) => false;
}
