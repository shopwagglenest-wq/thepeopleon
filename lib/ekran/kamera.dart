// by-code yuEZ
// Belge çekme: görüntü sürekli ölçülür, net ve aydınlıksa haber verir. Çekilen fotoğraf gönderilmeden önce gösterilir.
import 'dart:io';
import 'dart:math' show min;
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../arac.dart';
import '../parca/kabartma.dart';
import '../parca/alan.dart';
import '../parca/damla.dart';
import '../parca/ikon.dart';
import '../parca/parca.dart';
import '../parca/sayfa.dart';
import '../sunucu.dart';
import '../tema.dart';

// Parlaklık karelerinden okunurluk: '' iyi, 'karanlik', 'bulanik'
String okunurMu(Uint8List b, int en, int boy, int satir, [int adim = 1]) {
  var topla = 0.0, kare = 0.0, isik = 0.0, n = 0;
  final x0 = en ~/ 5, x1 = en - x0, y0 = boy ~/ 5, y1 = boy - y0;
  for (var y = y0; y < y1; y += 3) {
    for (var x = x0; x < x1; x += 3) {
      final i = y * satir + x * adim;
      if (i + satir >= b.length || i < satir) continue;
      final l = (4 * b[i] - b[i - adim] - b[i + adim] - b[i - satir] - b[i + satir]).toDouble();
      topla += l; kare += l * l; isik += b[i]; n++;
    }
  }
  if (n == 0) return '';
  final o = topla / n;
  return isik / n < 55 ? 'karanlik' : kare / n - o * o < 40 ? 'bulanik' : '';
}

// Belgenin nereden alınacağı: kamera, galeri ya da dosya
List<Widget> kaynaklar(BuildContext b) => [for (final (s, ad, alt, k) in [('kamera', 'Kamerayla çek', 'Fotoğrafını şimdi çekin', 'kamera'), ('resim', 'Galeriden seç', 'Fotoğrafı zaten varsa', 'galeri'), ('dosya', 'Dosyalardan seç', 'PDF, Word veya resim', 'dosya')])
      Kart(dis: const EdgeInsets.only(bottom: 10), ic: const EdgeInsets.symmetric(horizontal: 13, vertical: 10), basinca: () => Navigator.pop(b, k), child: Row(children: [Simge(s, boy: 42), const SizedBox(width: 13), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(c(ad), style: tip(16, w6)), Text(c(alt), style: tip(14, FontWeight.w400, yaziAcik))])), const Ikon('ok', boy: 18, renk: yaziAcik)]))];
Future<Dosya?> kaynaktan(String yol, String baslik) => yol == 'kamera' ? git<Dosya>(Kamera(baslik)) : dosyaSec(galeri: yol == 'galeri');
Future<Dosya?> belgeSor(String baslik) async {
  final yol = await pencere<String>((b) => Padding(padding: EdgeInsets.fromLTRB(kenar, 0, kenar, MediaQuery.paddingOf(b).bottom + 18), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(padding: const EdgeInsets.symmetric(vertical: 14), child: Text(baslik, style: tip(23, w7))), ...kaynaklar(b),
      ])));
  return yol == null ? null : kaynaktan(yol, baslik);
}

class Kamera extends StatefulWidget {
  const Kamera(this.baslik, {super.key, this.yuz = false, this.on = false});
  final bool yuz, on; // yuz: profil fotoğrafı, on: ön kamera
  final String baslik;
  @override
  State<Kamera> createState() => _KameraState();
}

class _KameraState extends State<Kamera> with WidgetsBindingObserver {
  CameraController? _k;
  String? _sorun, _durum; // _durum: okunurMu sonucu, null ise henüz ölçülmedi
  bool _flas = false, _cekiyor = false, _aciliyor = false;
  DateTime _olcum = DateTime(0);
  Uint8List? _foto;

  @override
  void initState() { super.initState(); WidgetsBinding.instance.addObserver(this); _ac(); }
  @override
  void dispose() { WidgetsBinding.instance.removeObserver(this); _k?.dispose(); super.dispose(); }
  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.paused) { final k = _k; if (mounted) setState(() { _k = null; _flas = false; }); k?.dispose(); }
    else if (s == AppLifecycleState.resumed && _k == null && _foto == null) { _ac(); }
  }

  Future<void> _ac() async {
    if (_aciliyor) return;
    _aciliyor = true;
    try {
      final l = await availableCameras();
      if (l.isEmpty) throw CameraException('yok', '');
      final k = CameraController(l.firstWhere((x) => x.lensDirection == (widget.on ? CameraLensDirection.front : CameraLensDirection.back), orElse: () => l.first), ResolutionPreset.veryHigh, enableAudio: false, imageFormatGroup: Platform.isIOS ? ImageFormatGroup.bgra8888 : ImageFormatGroup.yuv420);
      await k.initialize();
      if (!mounted) { k.dispose(); return; }
      setState(() { _k = k; _sorun = null; _durum = null; });
      await _olc();
    } on CameraException catch (e) {
      if (mounted) setState(() => _sorun = e.code.contains('Access') ? c('Kameraya izin verilmedi. Telefonun ayarlarından açabilir ya da dosyadan seçebilirsiniz.') : c('Kamera açılamadı. Fotoğrafı dosyadan seçebilirsiniz.'));
    } catch (_) {
      if (mounted) setState(() => _sorun = c('Kamera açılamadı. Fotoğrafı dosyadan seçebilirsiniz.'));
    } finally { _aciliyor = false; }
  }
  // Ölçüm açılamazsa çekim yine çalışır, yalnız uyarı görünmez
  Future<void> _olc() async {
    if (widget.yuz) return;
    try {
      await _k?.startImageStream((r) {
        final s = DateTime.now();
        if (s.difference(_olcum).inMilliseconds < 350 || !mounted) return;
        _olcum = s;
        final p = r.planes.first, y = okunurMu(p.bytes, r.width, r.height, p.bytesPerRow, Platform.isIOS ? 4 : p.bytesPerPixel ?? 1);
        if (y != _durum) setState(() => _durum = y);
      });
    } catch (_) { /* ölçüm yok */ }
  }

  Future<void> _cek() async {
    final k = _k;
    if (k == null || _cekiyor) return;
    titre();
    setState(() => _cekiyor = true);
    try {
      if (k.value.isStreamingImages) await k.stopImageStream();
      final f = await k.takePicture(), b = await f.readAsBytes();
      try { await File(f.path).delete(); } catch (_) { /* geçici dosya */ }
      if (_flas) { _flas = false; await k.setFlashMode(FlashMode.off); }
      if (!mounted) return;
      if (widget.yuz) { Navigator.pop(context, Dosya('foto.jpg', b)); return; }
      setState(() => _foto = b);
    } catch (_) { haber(c('Fotoğraf çekilemedi. Tekrar deneyin.'), kotu: true); await _olc(); }
    if (mounted) setState(() => _cekiyor = false);
  }
  Future<void> _tekrar() async { setState(() { _foto = null; _durum = null; }); if (_k == null) { await _ac(); } else { await _olc(); } }
  Future<void> _isik() async { try { await _k?.setFlashMode(_flas ? FlashMode.off : FlashMode.torch); if (mounted) setState(() => _flas = !_flas); } catch (_) { haber(c('Bu telefonda ışık açılamadı.'), kotu: true); } }
  Future<void> _dosya() async { final d = await dosyaSec(galeri: widget.yuz); if (d != null && mounted) Navigator.pop(context, d); }
  void _yardim() => pencere<void>((b) => Padding(padding: EdgeInsets.fromLTRB(kenar, 0, kenar, MediaQuery.paddingOf(b).bottom + 18), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(padding: const EdgeInsets.symmetric(vertical: 14), child: Text(c('Belge nasıl çekilir?'), style: tip(22, w7))),
        for (final (i, s) in ['Belgeyi düz ve boş bir yere koyun.', 'Dört köşesi de çerçevenin içinde kalsın.', 'Üstüne gölge ya da parlama düşmesin.', 'Yazılar net okununca çekin.'].indexed)
          Padding(padding: const EdgeInsets.only(bottom: 14), child: Row(children: [Container(width: 34, height: 34, alignment: Alignment.center, decoration: const Kabartma.nane(), child: Text('${i + 1}', style: tip(15, w7, koyuYesil))), const SizedBox(width: 13), Expanded(child: Text(c(s), style: tip(15.5)))])),
        const SizedBox(height: 6), Dugme(c('Tamam'), simge: 'tik', is_: () => Navigator.pop(b)),
      ])));

  Widget _yuvar(String simge, String ad, VoidCallback? f, [bool acikMi = false]) => Dokun(basinca: f, etiket: ad, kucul: .9, child: Container(width: 51, height: 51, alignment: Alignment.center, decoration: BoxDecoration(color: acikMi ? acik : const Color(0xCC2E3832), shape: BoxShape.circle), child: Ikon(simge, boy: 23, renk: acikMi ? yazi : Colors.white)));

  @override
  Widget build(BuildContext context) {
    final pay = MediaQuery.paddingOf(context), k = _k, hazir = k != null && k.value.isInitialized;
    final (soz, iyi) = switch (_durum) { '' => (c('Net görünüyor, çekebilirsiniz'), true), 'karanlik' => (c('Biraz karanlık, ışığı artırın'), false), 'bulanik' => (c('Net değil, telefonu sabit tutun'), false), _ => (c(widget.yuz ? 'Yüzünüz dairenin ortasında dursun' : 'Belgeyi çerçeveye yerleştirin'), false) };
    return AnnotatedRegion<SystemUiOverlayStyle>(value: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent, systemNavigationBarColor: Colors.transparent), child: Scaffold(
      backgroundColor: const Color(0xFF1B211D),
      body: Stack(fit: StackFit.expand, children: [
        const DecoratedBox(decoration: BoxDecoration(gradient: RadialGradient(center: Alignment(0, -.2), radius: 1, colors: [Color(0xFF3B4640), Color(0xFF1B211D)]))),
        if (_foto != null) Padding(padding: EdgeInsets.fromLTRB(16, pay.top + 76, 16, pay.bottom + 160), child: ClipRRect(borderRadius: BorderRadius.circular(22), child: Image.memory(_foto!, fit: BoxFit.contain)))
        else if (hazir) ClipRect(child: FittedBox(fit: BoxFit.cover, child: SizedBox(width: k.value.previewSize!.height, height: k.value.previewSize!.width, child: CameraPreview(k))))
        else Center(child: _sorun == null ? const Damla(renk: acik) : Padding(padding: const EdgeInsets.symmetric(horizontal: 44), child: Column(mainAxisSize: MainAxisSize.min, children: [const Ikon('kamera', boy: 42, renk: acik), const SizedBox(height: 16), Text(_sorun!, textAlign: TextAlign.center, style: tip(16, FontWeight.w400, Colors.white)), const SizedBox(height: 20), SizedBox(width: 220, child: Dugme(c('Dosyadan seç'), simge: 'resim', is_: () { _dosya(); }))]))),
        if (hazir && _foto == null) IgnorePointer(child: AnimatedBuilder(animation: k, builder: (_, _) => CustomPaint(painter: _Cerceve(pay.top + 86, pay.bottom + 252, iyi ? acik : Colors.white70, widget.yuz)))),
        Positioned(top: pay.top + 10, left: kenar, right: kenar, child: Row(children: [
          _yuvar('kapat', c('Kapat'), () => Navigator.pop(context)),
          Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: Text(widget.baslik, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: tip(17, w6, Colors.white)))),
          hazir && _foto == null && !widget.on ? _yuvar('flas', c('Işık'), _isik, _flas) : const SizedBox(width: 51),
        ])),
        if (_foto != null) Positioned(left: kenar, right: kenar, bottom: pay.bottom + 20, child: Column(children: [
          Dugme(c('Bu fotoğrafı kullan'), simge: 'tik', is_: () => Navigator.pop(context, Dosya('belge.jpg', _foto!))), const SizedBox(height: 10),
          Dugme(c('Tekrar çek'), simge: 'kamera', renk: geceAcik, is_: _tekrar),
        ]))
        else if (_sorun == null) Positioned(left: 0, right: 0, bottom: pay.bottom + 34, child: Column(children: [
          AnimatedContainer(duration: const Duration(milliseconds: 220), margin: const EdgeInsets.symmetric(horizontal: 24), padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11), decoration: BoxDecoration(color: iyi ? acik : const Color(0xE6F6F3EC), borderRadius: BorderRadius.circular(30)), child: Semantics(liveRegion: true, child: Row(mainAxisSize: MainAxisSize.min, children: [Ikon(iyi ? 'onay' : 'arama', boy: 21), const SizedBox(width: 10), Flexible(child: Text(soz, style: tip(15, w6)))]))),
          const SizedBox(height: 38),
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            _yuvar('resim', c('Dosyadan seç'), _dosya),
            Dokun(basinca: hazir ? _cek : null, etiket: c('Fotoğraf çek'), kucul: .92, child: Container(width: 82, height: 82, padding: const EdgeInsets.all(5), decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 4)), child: AnimatedContainer(duration: const Duration(milliseconds: 160), margin: EdgeInsets.all(_cekiyor ? 8 : 0), decoration: BoxDecoration(color: hazir ? kum : Colors.white38, shape: BoxShape.circle)))),
            widget.yuz ? const SizedBox(width: 51) : _yuvar('soru', c('Yardım'), _yardim),
          ]),
        ])),
      ]),
    ));
  }
}

// Dört köşe
class _Cerceve extends CustomPainter {
  _Cerceve(this.ust, this.alt, this.renk, this.daire);
  final bool daire;
  final double ust, alt;
  final Color renk;
  @override
  void paint(Canvas t, Size s) {
    final k = Rect.fromLTRB(34, ust, s.width - 34, s.height - alt), b = Paint()..style = PaintingStyle.stroke..strokeWidth = 4..color = renk;
    if (daire) { t.drawCircle(k.center, min(k.width, k.height) / 2, b); return; }
    const u = 42.0, r = 24.0;
    for (final (x, y, a, c) in [(k.left, k.top, 1, 1), (k.right, k.top, -1, 1), (k.left, k.bottom, 1, -1), (k.right, k.bottom, -1, -1)]) {
      t.drawPath(Path()..moveTo(x, y + u * c)..lineTo(x, y + r * c)..quadraticBezierTo(x, y, x + r * a, y)..lineTo(x + u * a, y), b);
    }
  }
  @override
  bool shouldRepaint(_Cerceve o) => o.renk != renk || o.ust != ust;
}
