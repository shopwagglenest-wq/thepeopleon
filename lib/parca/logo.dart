// by-code yuEZ
// Logo ve açılış hareketi: "on" yuvarlağının iki yarısı çaprazdan gelip birleşir, yana kayarken yazı harf harf açılır.
import 'package:flutter/material.dart';
import '../veri/logoyol.dart';
import 'ikon.dart';

const logoOran = 1264 / 384; // en / boy
const _disk = Color(0xFF678F74);
const _yay = Cubic(.3, 1.35, .5, 1), _ak = Cubic(.65, 0, .2, 1);
const logoSuresi = 2160;

class LogoBoya extends CustomPainter {
  LogoBoya(this.an, this.renk) : super(repaint: Listenable.merge([an, renk]));
  final Animation<double> an, renk; // renk: 0 açılışta beyaz yuvarlak, 1 yerinde yeşil yuvarlak
  double _ara(int bas, int sure, [Curve e = _ak]) => e.transform(((an.value * logoSuresi - bas) / sure).clamp(0.0, 1.0));
  @override
  void paint(Canvas t, Size s) {
    t..scale(s.width / 1264)..translate(-172, -76);
    void parca(String d, double k, Offset uzak) {
      if (k <= 0) return;
      t..save()..translate(uzak.dx * (1 - k), uzak.dy * (1 - k));
      t.drawPath(yolCiz(d, true), Paint()..color = Colors.white.withValues(alpha: k.clamp(0, 1)));
      t.restore();
    }
    for (final d in logoThe) { parca(d, _ara(1560, 420, _yay), const Offset(0, 60)); }
    for (final (i, d) in logoHarf.indexed) {
      final z = ((an.value * logoSuresi - 1700) / 460).clamp(0.0, 1.0);
      t..save()..translate(0, i == 2 ? -34 * 4 * z * (1 - z) : 0);
      parca(d, _ara(1170 + i * 60, 420), const Offset(112, 0));
      t.restore();
    }
    final c = _ara(1580, 480);
    if (c > 0) t..save()..clipRect(Rect.fromLTWH(250, 380, 460 * c, 80))..drawPath(yolCiz(logoCizgi, true), Paint()..color = const Color(0xFFC8E3CE))..restore();
    // İki yarım
    final k = _ara(150, 850, _yay), yan = _ara(1040, 620), gor = ((an.value * logoSuresi - 150) / 380).clamp(0.0, 1.0);
    t..save()..translate(1287 - 483 * (1 - yan), 284.7)..scale(1 + .25 * (1 - yan))..translate(-1287, -284.7);
    for (final ust in [true, false]) {
      final y = ust ? 1.0 : -1.0, kes = Path()..moveTo(1060, 344.5);
      kes..cubicTo(1240, 359.5, 1330, 209.5, 1540, 221.5)..lineTo(1540, ust ? 20 : 560)..lineTo(1060, ust ? 20 : 560)..close();
      t..save()..translate(1287 + 290 * y * (1 - k), 284.7 - 220 * y * (1 - k))..rotate(.66 * (1 - k))..scale(.7 + .3 * k)..translate(-1287, -284.7)..clipPath(kes);
      t.drawCircle(const Offset(1287, 284.7), 136, Paint()..color = Color.lerp(acilisRengi, Colors.white, renk.value)!.withValues(alpha: gor));
      t.drawPath(yolCiz(logoDisk, true), Paint()..color = Color.lerp(Colors.white, _disk, renk.value)!.withValues(alpha: gor));
      t.restore();
    }
    t.restore();
  }
  @override
  bool shouldRepaint(LogoBoya o) => false;
}

class Logo extends StatelessWidget {
  const Logo({super.key, this.en = 118, this.an = kAlwaysCompleteAnimation, this.renk = kAlwaysCompleteAnimation});
  final double en;
  final Animation<double> an, renk;
  @override
  Widget build(BuildContext context) => Semantics(label: 'The PeopleOn', image: true, child: CustomPaint(size: Size(en, en / logoOran), painter: LogoBoya(an, renk)));
}

const acilisRengi = Color(0xFF5B7F67);
