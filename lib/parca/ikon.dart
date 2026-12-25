// by-code yuEZ
import 'package:flutter/material.dart';
import 'package:path_parsing/path_parsing.dart';
import '../tema.dart';
import '../veri/ikonlar.dart';

class _Yol extends PathProxy {
  final yol = Path();
  @override
  void close() => yol.close();
  @override
  void cubicTo(double x1, double y1, double x2, double y2, double x3, double y3) => yol.cubicTo(x1, y1, x2, y2, x3, y3);
  @override
  void lineTo(double x, double y) => yol.lineTo(x, y);
  @override
  void moveTo(double x, double y) => yol.moveTo(x, y);
}

final _hazir = <String, Path>{};
Path yolCiz(String d, [bool delikli = false]) => _hazir.putIfAbsent(d, () { final p = _Yol(); writeSvgPathDataToPath(d, p); return p.yol..fillType = delikli ? PathFillType.evenOdd : PathFillType.nonZero; });

class _Boya extends CustomPainter {
  _Boya(this.parcalar, this.alan);
  final List<(String, Color)> parcalar;
  final double alan;
  @override
  void paint(Canvas t, Size s) {
    t.scale(s.width / alan);
    for (final (d, r) in parcalar) { t.drawPath(yolCiz(d), Paint()..color = r); }
  }
  @override
  bool shouldRepaint(_Boya o) => o.parcalar.length != parcalar.length || o.parcalar.last != parcalar.last;
}

// Çizimin kendi ortası karenin ortasına gelir, simge yuvarlağın içinde kaymaz
final _ortalar = <String, Offset>{};
Offset _orta(String d) => _ortalar.putIfAbsent(d, () => const Offset(12, 12) - yolCiz(d).getBounds().center);

class _Cizgi extends CustomPainter {
  _Cizgi(this.cizgi, this.ic, this.renk, this.dolgu);
  final String cizgi, ic;
  final Color renk;
  final Color? dolgu;
  @override
  void paint(Canvas t, Size s) {
    final o = s.width / 24, kalin = s.width <= 28 ? 2.1 : (2.45 + (s.width - 28) * .022) / o; // büyük simgenin çizgisi kabalaşmaz
    t..scale(o)..translate(_orta(cizgi).dx, _orta(cizgi).dy);
    if (dolgu != null && ic.isNotEmpty) t.drawPath(yolCiz(ic), Paint()..color = dolgu!);
    t.drawPath(yolCiz(cizgi), Paint()..style = PaintingStyle.stroke..strokeWidth = kalin..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..color = renk);
  }
  @override
  bool shouldRepaint(_Cizgi o) => o.cizgi != cizgi || o.renk != renk || o.dolgu != dolgu;
}

class Ikon extends StatelessWidget {
  const Ikon(this.ad, {super.key, this.boy = 24, this.renk = yazi, this.dolu = false, this.cift = false});
  final String ad;
  final double boy;
  final Color renk;
  final bool dolu, cift; // cift: koyu çizgi, içi açık yeşil
  @override
  Widget build(BuildContext context) {
    final [cizgi, ic] = ikonYol[ad]!;
    return CustomPaint(size: Size.square(boy), painter: _Cizgi(cizgi, ic, renk, cift ? acik : dolu ? renk.withValues(alpha: .28) : null));
  }
}

// Google, Apple ve LinkedIn kendi işaretleriyle
const _marka = <String, List<(String, Color)>>{
  'Google': [
    ('M21.6 12.2c0-.7-.1-1.4-.2-2H12v3.9h5.4a4.6 4.6 0 0 1-2 3v2.5h3.2c1.9-1.7 3-4.3 3-7.4z', Color(0xFF4285F4)),
    ('M12 22c2.7 0 5-.9 6.6-2.4l-3.2-2.5c-.9.6-2 1-3.4 1-2.6 0-4.8-1.8-5.6-4.1H3.1v2.6A10 10 0 0 0 12 22z', Color(0xFF34A853)),
    ('M6.4 14a6 6 0 0 1 0-3.9V7.5H3.1a10 10 0 0 0 0 9z', Color(0xFFFBBC05)),
    ('M12 6c1.5 0 2.8.5 3.8 1.5l2.9-2.9A10 10 0 0 0 3.1 7.5l3.3 2.6C7.2 7.7 9.4 6 12 6z', Color(0xFFEA4335)),
  ],
  'Apple': [('M16.4 12.6c0-2.2 1.8-3.3 1.9-3.4-1-1.5-2.6-1.7-3.2-1.7-1.3-.1-2.6.8-3.3.8-.7 0-1.7-.8-2.8-.8-1.5 0-2.8.8-3.6 2.1-1.5 2.6-.4 6.6 1.1 8.7.7 1.1 1.6 2.2 2.8 2.2 1.1 0 1.5-.7 2.9-.7 1.3 0 1.7.7 2.9.7 1.2 0 2-1.1 2.7-2.1.8-1.2 1.2-2.4 1.2-2.5 0 0-2.6-1-2.6-3.3zM14.3 6.1c.6-.7 1-1.7.9-2.7-.9 0-1.9.6-2.5 1.3-.6.6-1.1 1.6-.9 2.6.9.1 1.900-.5 2.5-1.200z', Color(0xFF000000))],
  'LinkedIn': [('M19.5 3h-15A1.5 1.5 0 0 0 3 4.5v15A1.5 1.5 0 0 0 4.5 21h15a1.5 1.5 0 0 0 1.5-1.5v-15A1.5 1.5 0 0 0 19.5 3zM8.5 18H5.900V9.700h2.600zM7.200 8.500a1.500 1.500 0 1 1 0-3 1.500 1.500 0 0 1 0 3zM18.100 18h-2.600v-4c0-1 0-2.200-1.300-2.200s-1.500 1-1.500 2.100V18h-2.600V9.700h2.500v1.100c.3-.7 1.200-1.300 2.400-1.300 2.600 0 3.100 1.700 3.100 3.900z', Color(0xFF0A66C2))],
};
class Marka extends StatelessWidget {
  const Marka(this.ad, {super.key, this.boy = 24});
  final String ad;
  final double boy;
  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(boy), painter: _Boya(_marka[ad]!, 24));
}
