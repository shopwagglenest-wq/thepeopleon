// by-code yuEZ
// Büyük başlık: [[...]] içindeki satır, ucu saçaklı fırça izinin üstüne yazılır. İz resim değildir, yazının boyuna göre çizilir.
import 'dart:math';
import 'package:flutter/material.dart';
import '../tema.dart';

TextStyle baslikYazi(double boy, Color renk) => tip(boy, w7, renk, 1.27).copyWith(letterSpacing: -boy * .04);

const _sacak = [(.34, -.91), (.18, -.83), (.83, -.8), (.52, -.72), (1.08, -.65), (.66, -.59), (1.25, -.5), (.78, -.41), (1.16, -.34), (.73, -.28), (1.08, -.19), (.5, -.11), (.92, -.05), (.37, .04), (.67, .11), (.18, .19)];
Path fircaYolu(double en, double f) {
  final p = Path()..moveTo(.04 * f, -.88 * f)..quadraticBezierTo(en * .45, -.99 * f, en + .34 * f, -.91 * f);
  for (final (x, y) in _sacak) { p.lineTo(en + x * f, y * f); }
  return p..lineTo(.12 * f, .27 * f)..quadraticBezierTo(-.25 * f, .1 * f, -.26 * f, -.11 * f)..quadraticBezierTo(-.26 * f, -.23 * f, -.21 * f, -.31 * f)..quadraticBezierTo(-.27 * f, -.42 * f, -.26 * f, -.52 * f)..quadraticBezierTo(-.24 * f, -.75 * f, .04 * f, -.88 * f)..close();
}

class Baslik {
  Baslik(String metin, this.boy, {TextScaler olcek = TextScaler.noScaling, this.ortada = false, this.renk = Colors.white, this.izRengi = firca_}) {
    for (final (i, p) in metin.split(RegExp(r'\[\[|\]\]')).indexed) {
      for (final s in p.split('\n')) { if (s.trim().isNotEmpty) satir.add((TextPainter(text: TextSpan(text: s.trim(), style: baslikYazi(boy, renk)), textDirection: TextDirection.ltr, textScaler: olcek)..layout(), i.isOdd, s.trim())); }
    }
    _olcek = olcek;
  }
  final double boy;
  final bool ortada;
  final Color renk, izRengi; // düz satırın ve fırça izinin rengi
  late final TextScaler _olcek;
  final satir = <(TextPainter, bool, String)>[];
  double get en => satir.fold(1, (a, s) => max(a, s.$1.width));
  double get yukseklik => satir.fold(0, (a, s) => a + s.$1.height);
  bool get izli => satir.any((s) => s.$2);
  String get metin => satir.map((s) => s.$3).join(' ');
  // iz: 1 fırça görünür, 0 düz beyaz yazı
  void ciz(Canvas t, {double iz = 1}) {
    var y = 0.0;
    for (final (p, firca, s) in satir) {
      final x = ortada ? (en - p.width) / 2 : 0.0, f = _olcek.scale(boy);
      if (firca && iz > 0) {
        final taban = y + p.computeDistanceToActualBaseline(TextBaseline.alphabetic);
        t..save()..translate(x, taban)..drawPath(fircaYolu(p.width, f), Paint()..color = izRengi.withValues(alpha: iz))..restore();
      }
      if (firca && iz > 0) { (TextPainter(text: TextSpan(text: s, style: baslikYazi(boy, Color.lerp(renk, yazi, iz)!)), textDirection: TextDirection.ltr, textScaler: _olcek)..layout()).paint(t, Offset(x, y)); } else { p.paint(t, Offset(x, y)); }
      y += p.height;
    }
  }
}
const firca_ = Color(0xFFECE4CF);

class Firca extends StatelessWidget {
  const Firca(this.metin, {super.key, required this.boy, this.ortada = false, this.renk = Colors.white, this.iz = firca_});
  final Color renk, iz;
  final bool ortada;
  final String metin;
  final double boy;
  @override
  Widget build(BuildContext context) {
    final b = Baslik(metin, boy, olcek: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.15), ortada: ortada, renk: renk, izRengi: iz);
    // Sığmayan başlık, saçak payıyla birlikte küçülür
    return Semantics(header: true, label: b.metin, child: LayoutBuilder(builder: (context, k) { final o = min(1.0, k.maxWidth / (b.en + boy * .6)); return CustomPaint(size: Size(b.en * o, b.yukseklik * o), painter: _Boya(b, o)); }));
  }
}

class _Boya extends CustomPainter {
  _Boya(this.b, this.o);
  final Baslik b;
  final double o;
  @override
  void paint(Canvas t, Size s) { t.scale(o); b.ciz(t); }
  @override
  bool shouldRepaint(_Boya e) => true;
}
