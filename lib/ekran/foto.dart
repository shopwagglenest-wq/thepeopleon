// by-code yuEZ
// Profil fotoğrafı: çek ya da seç, daireye yerleştir, küçültüp gönder.
import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import '../arac.dart';
import '../parca/alan.dart';
import '../parca/ikon.dart';
import '../parca/kabartma.dart';
import '../parca/parca.dart';
import '../parca/sayfa.dart';
import '../sunucu.dart';
import '../tema.dart';
import 'kamera.dart';

const _cikti = 320; // sunucuya giden karenin kenarı

// yol: '/foto' kendi fotoğrafı, '/adaylar/5/foto' aday için
void fotoDegistir(Widget yuz, {required String yol, required bool var_, required void Function(String?) bitti}) {
  Future<void> sec(bool cek) => dene(() async {
        final d = cek ? await git<Dosya>(Kamera(c('Fotoğraf çek'), yuz: true, on: yol == '/foto')) : await dosyaSec(galeri: true);
        if (d == null) return;
        final ui.Image r;
        try { r = (await (await ui.instantiateImageCodec(Uint8List.fromList(d.icerik), targetWidth: 1200, allowUpscaling: false)).getNextFrame()).image; } catch (_) { throw Hata(c('Bu fotoğraf açılamadı. Başka bir fotoğraf seçin.')); }
        final f = await git<String>(_Kirp(r, yol));
        r.dispose();
        if (f != null) { bitti(f); haber(c('Fotoğraf güncellendi')); }
      });
  menuAc(c('Profil fotoğrafı'), kisi: yuz, [
    ('kamera', c('Fotoğraf çek'), () => sec(true), false),
    ('resim', c('Galeriden seç'), () => sec(false), false),
    if (var_) ('cop', c('Fotoğrafı kaldır'), () => dene(() async { await sunucu.gonder('$yol/sil'); bitti(null); haber(c('Fotoğraf kaldırıldı')); }), true),
  ]);
}

// Büyük yuvarlak görsel ve köşesindeki kamera düğmesi
class BuyukYuz extends StatelessWidget {
  const BuyukYuz(this.yuz, {super.key, this.basinca});
  final Widget yuz;
  final VoidCallback? basinca;
  @override
  Widget build(BuildContext context) {
    final w = Container(
      // Kum rengi çerçeve ve koyu ara, arkadaki yeşil şeritle karışmaz
      padding: const EdgeInsets.all(5), decoration: BoxDecoration(shape: BoxShape.circle, color: gece, border: Border.all(color: kum, width: 3), boxShadow: const [BoxShadow(color: Color(0x59141B17), blurRadius: 16, offset: Offset(0, 5))]), child: yuz);
    return basinca == null ? w : Dokun(basinca: basinca, etiket: c('Profil fotoğrafını değiştir'), kucul: .95, child: Stack(clipBehavior: Clip.none, children: [w, Positioned(right: 0, bottom: 0, child: Container(width: 36, height: 36, alignment: Alignment.center, decoration: const Kabartma.nane(), foregroundDecoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: kum, width: 2.5)), child: const Ikon('kamera', boy: 18, renk: koyuYesil)))]));
  }
}

class _Kirp extends StatefulWidget {
  const _Kirp(this.r, this.yol);
  final ui.Image r;
  final String yol;
  @override
  State<_Kirp> createState() => _KirpState();
}

class _KirpState extends State<_Kirp> {
  final _yer = TransformationController();
  double _kenar = 0;
  @override
  void dispose() { _yer.dispose(); super.dispose(); }

  Future<void> _gonder() => dene(() async {
        final r = widget.r, kat = min(r.width, r.height) / _kenar, s = _yer.value.getMaxScaleOnAxis(), bas = _yer.toScene(Offset.zero);
        final kayit = ui.PictureRecorder(), t = Canvas(kayit), hedef = Rect.fromLTWH(0, 0, _cikti.toDouble(), _cikti.toDouble());
        t..drawRect(hedef, Paint()..color = Colors.white)..drawImageRect(r, Rect.fromLTWH(bas.dx * kat, bas.dy * kat, _kenar / s * kat, _kenar / s * kat), hedef, Paint()..filterQuality = FilterQuality.medium);
        final k = await kayit.endRecording().toImage(_cikti, _cikti), b = (await k.toByteData(format: ui.ImageByteFormat.rawRgba))!;
        k.dispose();
        final jpg = img.encodeJpg(img.Image.fromBytes(width: _cikti, height: _cikti, bytes: b.buffer, numChannels: 4), quality: 86);
        final y = await sunucu.yukle(widget.yol, Dosya('foto.jpg', jpg));
        if (mounted) Navigator.pop(context, y['foto'] as String);
      });

  @override
  Widget build(BuildContext context) {
    final pay = MediaQuery.paddingOf(context), r = widget.r, oran = r.width / r.height;
    return AnnotatedRegion<SystemUiOverlayStyle>(value: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent, systemNavigationBarColor: Colors.transparent), child: Scaffold(
      backgroundColor: gece,
      body: Column(children: [
        SizedBox(height: pay.top + 8),
        Padding(padding: const EdgeInsets.symmetric(horizontal: kenar), child: Row(children: [
          Yuvarlak('kapat', etiket: c('Kapat'), basinca: () => Navigator.pop(context)),
          Expanded(child: Text(c('Fotoğrafı yerleştirin'), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: tip(18, w7, Colors.white))),
          const SizedBox(width: 48),
        ])),
        Expanded(child: Center(child: LayoutBuilder(builder: (context, k) {
          final e = min(k.maxWidth - 2 * kenar, k.maxHeight - 40).clamp(120.0, 460.0), w = e * max(1, oran), h = e * max(1, 1 / oran);
          if (_kenar != e) { _kenar = e; _yer.value = Matrix4.translationValues(-(w - e) / 2, -(h - e) * .35, 0); }
          return SizedBox(width: e, height: e, child: Stack(fit: StackFit.expand, children: [
            ClipRRect(borderRadius: BorderRadius.circular(32), child: InteractiveViewer(transformationController: _yer, constrained: false, minScale: 1, maxScale: 5, child: SizedBox(width: w, height: h, child: RawImage(image: r, fit: BoxFit.fill, filterQuality: FilterQuality.medium)))),
            const IgnorePointer(child: CustomPaint(painter: _Daire())),
          ]));
        }))),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 40), child: Text(c('Parmağınızla kaydırın, iki parmakla yakınlaştırın.'), textAlign: TextAlign.center, style: tip(15, FontWeight.w400, Colors.white70))),
        Padding(padding: EdgeInsets.fromLTRB(kenar, 22, kenar, pay.bottom + 20), child: Dugme(c('Bu fotoğrafı kullan'), simge: 'tik', is_: _gonder)),
      ]),
    ));
  }
}

class _Daire extends CustomPainter {
  const _Daire();
  @override
  void paint(Canvas t, Size s) {
    final d = Rect.fromCircle(center: s.center(Offset.zero), radius: s.width / 2 - 3);
    t.drawPath(Path()..fillType = PathFillType.evenOdd..addRRect(RRect.fromRectAndRadius((Offset.zero & s).inflate(1), const Radius.circular(32)))..addOval(d), Paint()..color = const Color(0xB31F2722));
    t.drawOval(d, Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = acik);
  }
  @override
  bool shouldRepaint(_Daire o) => false;
}
