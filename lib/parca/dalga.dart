// by-code yuEZ
// Dalgalar burada çizilir, resim ya da video değildir. Her biri kendi yerinde yavaşça kıvrılır.
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../tema.dart';

// Bütün ekranların dalgası aynı saatle kıvrılır, ekran değişince sıçramaz. Hareket yavaş olduğu için saniyede 30 kare yeter,
// uygulama arkadayken saat durur: pil boşa harcanmaz.
class DalgaSaati extends StatefulWidget {
  const DalgaSaati({super.key, required this.child});
  final Widget child;
  static final an = ValueNotifier<double>(0);
  @override
  State<DalgaSaati> createState() => _DalgaSaatiState();
}

class _DalgaSaatiState extends State<DalgaSaati> with WidgetsBindingObserver {
  static const _kare = Duration(milliseconds: 33);
  Timer? _t;
  bool _dursun = false, _onde = true;
  void _ayarla() {
    if (_dursun || !_onde) { _t?.cancel(); _t = null; } else { _t ??= Timer.periodic(_kare, (_) => DalgaSaati.an.value += _kare.inMicroseconds / 1e6); }
  }
  @override
  void initState() { super.initState(); WidgetsBinding.instance.addObserver(this); }
  @override
  void didChangeAppLifecycleState(AppLifecycleState d) { _onde = d == AppLifecycleState.resumed || d == AppLifecycleState.inactive; _ayarla(); }
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _dursun = MediaQuery.disableAnimationsOf(context);
    _ayarla();
  }
  @override
  void dispose() { _t?.cancel(); WidgetsBinding.instance.removeObserver(this); super.dispose(); }
  @override
  Widget build(BuildContext context) => widget.child;
}

double _oyna(double z, num i) => .5 * sin(z * 1.05 + i * .55) * (.8 + .2 * sin(z * .31 + i));

// Sağ üst köşeden inen üç şerit. Her şerit dört noktalı bir eğridir: x ekran eninin payı, y piksel.
typedef _Egri = List<Offset>;
const _kose = <_Egri>[ // olağan hali
  [Offset(.34, -1), Offset(.49, 67), Offset(.68, 142), Offset(1.01, 145)], [Offset(.437, -1), Offset(.57, 50), Offset(.72, 98), Offset(1.01, 102)], [Offset(.546, -1), Offset(.66, 32), Offset(.79, 60), Offset(1.01, 59)],
];
const _egik = <_Egri>[ // üyelik ekranı: çapraz iner
  [Offset(.462, -1), Offset(.6, 95), Offset(.76, 172), Offset(.96, 312)], [Offset(.555, -1), Offset(.7, 100), Offset(.86, 160), Offset(1.01, 234)], [Offset(.67, -1), Offset(.77, 60), Offset(.88, 108), Offset(1.01, 166)],
];
const _supuren = <_Egri>[ // açılışta buradan süpürerek yerine gelir
  [Offset(-1.3, 300), Offset(-.7, 420), Offset(-.2, 640), Offset(.6, 900)], [Offset(-1.1, 260), Offset(-.5, 400), Offset(0, 600), Offset(.9, 860)], [Offset(-.8, 200), Offset(-.2, 360), Offset(.3, 540), Offset(1.2, 800)],
];
// k: 0 süpürme başı, 1 yerinde. uye: 0 olağan, 1 üyelik. sonuk: sohbet gibi küçük başlıklarda koyu tonlar.
void koseDalgasi(Canvas t, Size s, double z, {double k = 1, double uye = 0, double boy = 145, bool sonuk = false}) {
  if (k <= 0) return;
  final w = s.width, renkler = sonuk ? const [Color(0xFF465248), Color(0xFF3D4C42), Color(0xFF364339)] : [acik, orta, Color.lerp(const Color(0xFF566E5C), const Color(0xFF3F5B47), uye)!];
  for (var i = 0; i < 3; i++) {
    final kk = ((k * 1.25 - i * .08)).clamp(0.0, 1.0);
    Offset n(int j) {
      final hedef = Offset.lerp(_kose[i][j], _egik[i][j], uye)!, p = kk >= 1 ? hedef : Offset.lerp(_supuren[i][j], hedef, kk)!;
      return Offset(p.dx * w + 18 * _oyna(z, i + j), p.dy * boy / 145 + (p.dy < 0 ? 0 : 20 * _oyna(z, i * 1.1 + j * .9 + 1)));
    }
    final a = n(0), b = n(1), c = n(2), d = n(3);
    final p = Path()..moveTo(a.dx, a.dy)..cubicTo(b.dx, b.dy, c.dx, c.dy, d.dx, d.dy)..lineTo(w + 4, d.dy + max(0, w + 4 - d.dx) * (d.dy - c.dy) / max(1, d.dx - c.dx))..lineTo(w + 4, -2)..lineTo(a.dx, -2)..close();
    t.drawPath(p, Paint()..color = renkler[i]);
  }
}

// Sayfanın zemini: kremden yeşile kat kat inen dört dalga. Kaydırınca yerinde durur.
void zeminCiz(Canvas t, Size s, double z, {double gir = 1}) {
  final w = s.width, h = s.height;
  t.drawRect(Offset.zero & s, Paint()..color = kum);
  const yer = [.449, .626, .757, .868];
  for (var i = 0; i < 4; i++) {
    final b = h * yer[i] + (1 - gir) * h * (.5 + i * .12), o = 12 * _oyna(z * .7, i * 2 + 3), e = h * .034;
    t.drawPath(Path()..moveTo(-1, b + o)..cubicTo(w * .15, b - e * .95 + o, w * .3, b - e * .8 - o, w * .5, b - e * .22)..cubicTo(w * .68, b + e * .32 + o, w * .84, b - e * .5, w + 1, b - e * 1.6 - o)..lineTo(w + 1, h + 1)..lineTo(-1, h + 1)..close(), Paint()..color = zeminDalga[i]);
  }
}

class Zemin extends StatelessWidget {
  const Zemin({super.key});
  @override
  Widget build(BuildContext context) => RepaintBoundary(child: CustomPaint(size: Size.infinite, painter: _ZeminBoya()));
}

class _ZeminBoya extends CustomPainter {
  _ZeminBoya() : super(repaint: DalgaSaati.an);
  @override
  void paint(Canvas t, Size s) => zeminCiz(t, s, DalgaSaati.an.value);
  @override
  bool shouldRepaint(_ZeminBoya o) => false;
}

// Koyu alanın alt kenarı: ortada yükselip sağda hafif inen dalga. alt: sol kenarın yeri, dalga: kıvrım yüksekliği,
// kose: köşe yuvarlatma (altındaki açık sayfa için +, koyu başlığın kendisi için -)
Path koyuAlan(Size s, double alt, double z, {double dalga = 0, double kose = 0}) {
  final w = s.width, r = kose.abs(), p = Path()..moveTo(-1, -200);
  double y(double x) {
    final u = x / w, m = min(x, w - x), k = m < r ? r - sqrt(max(0, r * r - (r - m) * (r - m))) : 0.0;
    final kivrim = u < .47 ? .5 - .5 * cos(pi * u / .47) : .15 + .425 * (1 + cos(pi * min(1, (u - .47) / .45)));
    return alt - dalga * kivrim + (dalga > 0 ? dalga * .5 * _oyna(z, u * 6 + 2) : 0) + (kose < 0 ? -k : k);
  }
  for (var x = 0.0; x < w; x += x < r || x > w - r - 4 ? 1.5 : 5) { p.lineTo(x, y(x)); }
  return p..lineTo(w + 1, y(w))..lineTo(w + 1, -200)..close();
}
