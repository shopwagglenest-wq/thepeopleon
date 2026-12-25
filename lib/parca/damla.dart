// by-code yuEZ
// Bekleme işareti: iki damla birbirinin içinden geçer, yaklaşınca sıvı gibi birleşir, uzaklaşınca kopar.
import 'dart:math';
import 'package:flutter/material.dart';
import '../tema.dart';

const _b = 7.0, _k = 4.6; // büyük ve küçük damlanın yarıçapı

Path damlaYolu(double an) {
  final s = sin(an * 5.2) * 15, x1 = -s * .3, x2 = s, d = (x2 - x1).abs(), yon = (x2 - x1).sign;
  final p = Path()..addOval(Rect.fromCircle(center: Offset(x1, 0), radius: _b))..addOval(Rect.fromCircle(center: Offset(x2, 0), radius: _k));
  const bag = 17.0;
  if (d <= _b - _k || d > bag) return p;
  final ic = d < _b + _k, i1 = ic ? acos((_b * _b + d * d - _k * _k) / (2 * _b * d)) : 0.0, i2 = ic ? acos((_k * _k + d * d - _b * _b) / (2 * _k * d)) : 0.0;
  final ac = acos((_b - _k) / d), v = .62 * (1 - pow(d / bag, 4)) + .06, a1 = i1 + (ac - i1) * v, a2 = pi - i2 - (pi - i2 - ac) * v;
  Offset n(double x, double y, double a) => Offset(x + yon * cos(a) * y, sin(a) * y);
  final p1 = n(x1, _b, a1), p2 = n(x2, _k, a2), g = min(v * 2.4, (p1 - p2).distance / (_b + _k)) * min(1, d * 2 / (_b + _k));
  final h1 = Offset(p1.dx + yon * sin(a1) * _b * g, p1.dy - cos(a1) * _b * g), h2 = Offset(p2.dx - yon * sin(a2) * _k * g, p2.dy + cos(a2) * _k * g);
  final kopru = Path()
    ..moveTo(p1.dx, p1.dy)..cubicTo(h1.dx, h1.dy, h2.dx, h2.dy, p2.dx, p2.dy)
    ..lineTo(p2.dx, -p2.dy)..cubicTo(h2.dx, -h2.dy, h1.dx, -h1.dy, p1.dx, -p1.dy)..close();
  return Path.combine(PathOperation.union, p, kopru);
}

class _Boya extends CustomPainter {
  _Boya(this.an, this.renk) : super(repaint: an);
  final Animation<double> an;
  final Color renk;
  @override
  void paint(Canvas t, Size s) => t..translate(s.width / 2, s.height / 2)..drawPath(damlaYolu(an.value * 60), Paint()..color = renk);
  @override
  bool shouldRepaint(_Boya o) => o.renk != renk;
}

class Damla extends StatefulWidget {
  const Damla({super.key, this.renk = yesil});
  final Color renk;
  @override
  State<Damla> createState() => _DamlaState();
}

class _DamlaState extends State<Damla> with SingleTickerProviderStateMixin {
  late final _an = AnimationController(vsync: this, duration: const Duration(minutes: 1))..repeat();
  @override
  void dispose() { _an.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Semantics(label: '…', child: CustomPaint(size: const Size(48, 20), painter: _Boya(_an, widget.renk)));
}
