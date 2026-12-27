// by-code yuEZ
// Kişinin yuvarlak görseli: fotoğrafı varsa o, yoksa çizilmiş varsayılan kişi. Firmada simge, bizde kendi işaretimiz durur.
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../sunucu.dart';
import '../tema.dart';
import 'kabartma.dart';
import 'ikon.dart' hide Marka;
import 'logo.dart';

// İnen fotoğraflar bellekte kalır, liste kayarken yeniden istenmez.
final _resimler = <String, Uint8List>{};
final _yolda = <String, Future<Uint8List?>>{};
Future<Uint8List?> _resimAl(String ad) => _yolda[ad] ??= () async {
      try {
        final b = await sunucu.resim(ad);
        if (_resimler.length > 150) _resimler.remove(_resimler.keys.first);
        return _resimler[ad] = b;
      } on Hata { return null; } finally { _yolda.remove(ad); }
    }();
void resimleriUnut() => _resimler.clear();

class Yuz extends StatefulWidget {
  const Yuz(this.ad, {super.key, this.foto, this.simge, this.biz = false, this.boy = 50, this.halka = false, this.kare = false});
  Yuz.k(Map k, {super.key, this.boy = 50, this.halka = false, this.kare = false}) : ad = '${k['ad'] ?? ''}', foto = k['foto'], simge = null, biz = false;
  final String ad;
  final String? foto, simge;
  final double boy;
  final bool halka, biz, kare; // kare: aday kartındaki köşeleri yuvarlak görsel
  @override
  State<Yuz> createState() => _YuzState();
}

class _YuzState extends State<Yuz> {
  Uint8List? _b;
  bool _hazirdi = false;
  @override
  void initState() { super.initState(); _al(); }
  @override
  void didUpdateWidget(Yuz o) { super.didUpdateWidget(o); if (o.foto != widget.foto) _al(); }
  void _al() {
    final f = widget.foto;
    _b = f == null ? null : _resimler[f];
    _hazirdi = _b != null;
    if (f != null && _b == null) _resimAl(f).then((b) { if (mounted && widget.foto == f && b != null) setState(() => _b = b); });
  }
  @override
  Widget build(BuildContext context) {
    final boy = widget.boy, b = _b, kose = widget.kare ? boy * .3 : boy / 2;
    return ExcludeSemantics(child: Container(
      width: boy, height: boy, alignment: Alignment.center, decoration: widget.biz ? const Kabartma.koyu() : Kabartma.nane(r: kose),
      foregroundDecoration: BoxDecoration(borderRadius: BorderRadius.circular(kose), border: Border.all(color: widget.halka ? orta : const Color(0xB3FFFFFF), width: widget.halka ? 2 : 1.2)),
      child: widget.biz ? Logo(en: boy * .8) : widget.simge != null ? Ikon(widget.simge!, boy: boy * .42, renk: koyuYesil) : ClipRRect(borderRadius: BorderRadius.circular(kose), child: Stack(fit: StackFit.expand, children: [
        CustomPaint(painter: _Kisi(widget.ad.codeUnits.fold(0, (t, x) => t + x) % 3)),
        if (b != null) Image.memory(b, fit: BoxFit.cover, gaplessPlayback: true, cacheWidth: (boy * MediaQuery.devicePixelRatioOf(context)).round().clamp(40, 320), filterQuality: FilterQuality.medium,
            errorBuilder: (_, _, _) => const SizedBox(), frameBuilder: (_, w, kare, hemen) => hemen || _hazirdi ? w : AnimatedOpacity(opacity: kare == null ? 0 : 1, duration: const Duration(milliseconds: 260), child: w)),
      ])),
    ));
  }
}

// Fotoğrafı olmayanın görseli: baş ve omuz, uygulamanın üç renginden biriyle
class _Kisi extends CustomPainter {
  const _Kisi(this.tur);
  final int tur;
  static const _renk = [(Color(0xFFE4EFE5), Color(0xFFBAD6BF), Color(0xFF7FA688), Color(0xFF557560)), (Color(0xFFF6F0E2), Color(0xFFE2D6BA), Color(0xFFB7A57C), Color(0xFF85764F)), (Color(0xFFE3EDEE), Color(0xFFB9D0D1), Color(0xFF7DA0A2), Color(0xFF527072))];
  @override
  void paint(Canvas t, Size s) {
    final w = s.width, k = Offset.zero & s;
    final (z1, z2, k1, k2) = _renk[tur];
    Paint boya(Rect r, Color a, Color b) => Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [a, b]).createShader(r);
    t.drawRect(k, boya(k, z1, z2));
    final govde = Rect.fromCenter(center: Offset(w * .5, w * 1.0), width: w * .78, height: w * .74), bas = Rect.fromCenter(center: Offset(w * .5, w * .4), width: w * .33, height: w * .37);
    t.drawOval(govde, boya(govde, k1, k2));
    t.drawOval(bas, boya(bas, Color.lerp(k1, Colors.white, .3)!, k1));
  }
  @override
  bool shouldRepaint(_Kisi o) => o.tur != tur;
}
