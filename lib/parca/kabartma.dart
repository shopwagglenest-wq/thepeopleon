// by-code yuEZ
// Uygulamanın yüzeyleri: hafif kabarık, üstten ışık alan cam. Düğme, alan, kart ve menü hep buradan boyanır.
import 'package:flutter/material.dart';
import '../tema.dart';

class Kabartma extends Decoration {
  const Kabartma({required this.ust, required this.alt, required this.isik, this.kenar = const Color(0x00FFFFFF), this.r = 100, this.kalin = 1.4, this.golge = const BoxShadow(color: Color(0x1F2B3A30), blurRadius: 16, offset: Offset(0, 7)), this.dip});
  final Color ust, alt, isik, kenar; // isik: üst kenardaki parlak çizgi, kenar: alttaki
  final double r, kalin;
  final BoxShadow? golge, dip; // golge: aşağı yayılan, dip: kartın hemen altındaki ince gölge

  const Kabartma.beyaz({double r = 100, BoxShadow? golge = const BoxShadow(color: Color(0x1F2B3A30), blurRadius: 16, offset: Offset(0, 7))}) : this(ust: const Color(0xFFFEFDFB), alt: const Color(0xFFF3F7F1), isik: Colors.white, kenar: const Color(0xE6FFFFFF), r: r, golge: golge);
  const Kabartma.cam({double r = 100}) : this(ust: const Color(0xF5F4F8F5), alt: const Color(0xF5D9E8DB), isik: Colors.white, kenar: const Color(0xD9FFFFFF), r: r, kalin: 1.8);
  const Kabartma.koyu({double r = 100}) : this(ust: const Color(0xFF424E46), alt: const Color(0xFF29322C), isik: const Color(0xFF7A867D), kenar: const Color(0xFF566159), r: r, golge: const BoxShadow(color: Color(0x33141B17), blurRadius: 12, offset: Offset(0, 5)));
  // Liste simgelerinin yuvarlağı: üstü beyaz, altı zemine karışır
  const Kabartma.simge() : this(ust: Colors.white, alt: const Color(0xFFDCE9DE), isik: Colors.white, golge: null, kalin: 0);
  const Kabartma.nane() : this(ust: const Color(0xFFDCE9DE), alt: acik, isik: Colors.white, kenar: const Color(0xB3FFFFFF), golge: const BoxShadow(color: Color(0x1A2B3A30), blurRadius: 7, offset: Offset(0, 3)), kalin: 1.5);
  const Kabartma.uyari() : this(ust: const Color(0xFFFFF6DF), alt: const Color(0xFFF8E0A9), isik: Colors.white, kenar: const Color(0xB3FFFFFF), golge: const BoxShadow(color: Color(0x1A2B3A30), blurRadius: 7, offset: Offset(0, 3)), kalin: 1.5);
  const Kabartma.pembe() : this(ust: const Color(0xFFFAE9E5), alt: const Color(0xFFF3CFC8), isik: Colors.white, kenar: const Color(0xB3FFFFFF), golge: const BoxShadow(color: Color(0x1A2B3A30), blurRadius: 7, offset: Offset(0, 3)), kalin: 1.5);
  // Süreç adımının yuvarlağı: biten yeşil, şu anki sarı çerçeveli, bekleyen boş
  factory Kabartma.adim(String hal, {bool kotu = false}) => hal == 'bitti' ? Kabartma.renk(yesil, golgeli: false) : hal == 'simdi' ? Kabartma(ust: kotu ? const Color(0xFFFAE9E5) : const Color(0xFFFFF6DF), alt: kotu ? const Color(0xFFF3CFC8) : const Color(0xFFF8E0A9), isik: kotu ? kirmizi : altin, kenar: kotu ? kirmizi : altin, golge: null, kalin: 3) : const Kabartma(ust: Colors.white, alt: Color(0xFFECF1EA), isik: orta, kenar: orta, golge: null, kalin: 2);
  const Kabartma.sonuk() : this(ust: const Color(0xFFF8F5EE), alt: const Color(0xFFE9E3D5), isik: Colors.white, kenar: const Color(0xB3FFFFFF), golge: const BoxShadow(color: Color(0x1A2B3A30), blurRadius: 7, offset: Offset(0, 3)), kalin: 1.5);
  factory Kabartma.renk(Color z, {double r = 100, bool golgeli = true}) => Kabartma(ust: Color.lerp(z, Colors.white, .09)!, alt: Color.lerp(z, Colors.black, .09)!, isik: Color.lerp(z, Colors.white, .5)!, kenar: Color.lerp(z, Colors.white, .28)!, r: r, golge: golgeli ? BoxShadow(color: Color.lerp(z, Colors.black, .5)!.withValues(alpha: .24), blurRadius: 14, offset: const Offset(0, 7)) : null);

  // Zeminden kalkık kart. renk boşsa beyazdır, cerceve verilirse kenarı o renkle çizilir.
  factory Kabartma.kart({Color? renk, double r = 28, bool basili = false, Color? cerceve}) {
    final k = renk == null ? const Kabartma.beyaz() : Kabartma.renk(renk), guc = (renk?.computeLuminance() ?? 1) > .4 ? 1.0 : 1.9;
    BoxShadow g(double a, double blur, double y, double yay) => BoxShadow(color: koyuYesil.withValues(alpha: a * guc), blurRadius: blur, offset: Offset(0, y), spreadRadius: yay);
    return Kabartma(ust: k.ust, alt: k.alt, isik: cerceve ?? k.isik, kenar: cerceve ?? k.kenar, r: r, kalin: cerceve == null ? 1 : 1.8, golge: basili ? g(.12, 9, 3, -2) : g(.17, 28, 14, -7), dip: basili ? g(.08, 2, .5, 0) : g(.09, 4, 1.5, 0));
  }

  @override
  EdgeInsetsGeometry get padding => EdgeInsets.zero;
  @override
  bool hitTest(Size size, Offset p, {TextDirection? textDirection}) => RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(r)).contains(p);
  @override
  Path getClipPath(Rect k, TextDirection y) => Path()..addRRect(_sekil(k));
  RRect _sekil(Rect k) => RRect.fromRectAndRadius(k, Radius.circular(r.clamp(0, k.shortestSide / 2)));
  @override
  Kabartma? lerpFrom(Decoration? a, double t) => a is Kabartma ? _ara(a, this, t) : super.lerpFrom(a, t) as Kabartma?;
  static Kabartma _ara(Kabartma a, Kabartma b, double t) => Kabartma(ust: Color.lerp(a.ust, b.ust, t)!, alt: Color.lerp(a.alt, b.alt, t)!, isik: Color.lerp(a.isik, b.isik, t)!, kenar: Color.lerp(a.kenar, b.kenar, t)!, r: a.r + (b.r - a.r) * t, kalin: a.kalin + (b.kalin - a.kalin) * t, golge: BoxShadow.lerp(a.golge, b.golge, t), dip: BoxShadow.lerp(a.dip, b.dip, t));
  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) => _KabartmaBoya(this);
  @override
  bool operator ==(Object o) => o is Kabartma && o.ust == ust && o.alt == alt && o.isik == isik && o.kenar == kenar && o.r == r && o.kalin == kalin && o.golge == golge && o.dip == dip;
  @override
  int get hashCode => Object.hash(ust, alt, isik, kenar, r, kalin, golge, dip);
}

// Zeminden kalkık duran kart. Gölgesi koyu yeşilin açık halidir; basınca kart içeri çöker, gölgesi kısalır.
class YuksekKart extends StatefulWidget {
  const YuksekKart({super.key, required this.child, required this.ic, this.renk, this.basinca, this.r = 28});
  final Widget child;
  final EdgeInsets ic;
  final Color? renk; // boşsa beyaz kart
  final VoidCallback? basinca;
  final double r;
  @override
  State<YuksekKart> createState() => _YuksekState();
}

class _YuksekState extends State<YuksekKart> {
  bool _basili = false;
  void _bas(bool b) { if (widget.basinca != null && b != _basili) setState(() => _basili = b); }
  @override
  Widget build(BuildContext context) {
    final sure = Duration(milliseconds: _basili ? 110 : 260);
    return Semantics(button: widget.basinca != null ? true : null, child: GestureDetector(
      onTap: widget.basinca, onTapDown: (_) => _bas(true), onTapUp: (_) => _bas(false), onTapCancel: () => _bas(false),
      child: AnimatedScale(scale: _basili ? .982 : 1, duration: sure, curve: Curves.easeOut, child: AnimatedContainer(
        duration: sure, curve: Curves.easeOut, width: double.infinity, padding: widget.ic,
        decoration: Kabartma.kart(renk: widget.renk, r: widget.r, basili: _basili),
        child: widget.child,
      )),
    ));
  }
}

class _KabartmaBoya extends BoxPainter {
  _KabartmaBoya(this.d);
  final Kabartma d;
  @override
  void paint(Canvas t, Offset o, ImageConfiguration a) {
    final k = o & a.size!, s = d._sekil(k);
    for (final b in [d.golge, d.dip].nonNulls) {
      // Cam yüzeyin altından gölge görünmesin diye gölge yalnız dışarı çizilir
      t..save()..clipPath(Path()..fillType = PathFillType.evenOdd..addRect(k.inflate(60))..addRRect(s.deflate(1)));
      t..drawRRect(s.shift(b.offset).inflate(b.spreadRadius), b.toPaint())..restore();
    }
    LinearGradient g(Color x, Color y) => LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [x, y]);
    t.drawRRect(s, Paint()..shader = g(d.ust, d.alt).createShader(k));
    if (d.kalin > 0) t.drawRRect(s.deflate(d.kalin / 2), Paint()..style = PaintingStyle.stroke..strokeWidth = d.kalin..shader = g(d.isik, d.kenar).createShader(k));
  }
}
