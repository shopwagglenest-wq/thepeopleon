// by-code yuEZ
// Küçük hareketler: şu anki adımın nabzı, çizilerek gelen tik, değişince yumuşak geçen etiket.
import 'dart:math';
import 'package:flutter/material.dart';
import '../tema.dart';

// Çocuğun çevresinden dışa yayılan halka. Yayılır, dinlenir, yeniden başlar.
class Nabiz extends StatefulWidget {
  const Nabiz({super.key, required this.renk, required this.child, this.acik = true, this.yay = 9});
  final Color renk;
  final Widget child;
  final bool acik;
  final double yay;
  @override
  State<Nabiz> createState() => _NabizState();
}

class _NabizState extends State<Nabiz> with SingleTickerProviderStateMixin {
  late final _an = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400));
  void _ayarla() { final calis = widget.acik && !MediaQuery.disableAnimationsOf(context); if (calis == _an.isAnimating) return; calis ? _an.repeat() : _an.reset(); }
  @override
  void didChangeDependencies() { super.didChangeDependencies(); _ayarla(); }
  @override
  void didUpdateWidget(Nabiz o) { super.didUpdateWidget(o); _ayarla(); }
  @override
  void dispose() { _an.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => CustomPaint(painter: _NabizBoya(_an, widget.renk, widget.yay), child: widget.child);
}

class _NabizBoya extends CustomPainter {
  _NabizBoya(this.an, this.renk, this.yay) : super(repaint: an);
  final Animation<double> an;
  final Color renk;
  final double yay;
  @override
  void paint(Canvas t, Size s) {
    final x = (an.value / .62).clamp(0.0, 1.0);
    if (x <= 0 || x >= 1) return;
    t.drawCircle(s.center(Offset.zero), s.shortestSide / 2 + yay * Curves.easeOut.transform(x), Paint()..color = renk.withValues(alpha: .34 * (1 - x)));
  }
  @override
  bool shouldRepaint(_NabizBoya o) => o.renk != renk;
}

// Kalemle çizilir gibi gelen tik
class TikCiz extends StatelessWidget {
  const TikCiz({super.key, this.boy = 18, this.renk = koyuYesil, this.bekle = 0});
  final double boy, bekle; // bekle: çizim başlamadan geçen oran
  final Color renk;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(tween: Tween(begin: 0, end: 1), duration: const Duration(milliseconds: 620), curve: Interval(bekle, 1, curve: Curves.easeOutCubic), builder: (_, t, _) => CustomPaint(size: Size.square(boy), painter: _TikBoya(t, renk)));
}

class _TikBoya extends CustomPainter {
  _TikBoya(this.t, this.renk);
  final double t;
  final Color renk;
  @override
  void paint(Canvas c, Size s) {
    if (t <= 0) return;
    final p = Path()..moveTo(s.width * .17, s.height * .53)..lineTo(s.width * .4, s.height * .75)..lineTo(s.width * .84, s.height * .27), o = p.computeMetrics().first;
    c.drawPath(o.extractPath(0, o.length * t), Paint()..color = renk..style = PaintingStyle.stroke..strokeWidth = max(1.8, s.width * .125)..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round);
  }
  @override
  bool shouldRepaint(_TikBoya o) => o.t != t || o.renk != renk;
}
