// by-code yuEZ
// Form alanları ve alttan açılan pencereler. Takvim, saat ve seçim listesi telefonun değil uygulamanın kendi çizimidir.
import 'dart:typed_data' show ByteBuffer;
import 'dart:ui' as ui;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import '../arac.dart';
import '../sunucu.dart';
import '../tema.dart';
import '../veri/adlar.dart';
import 'butun.dart';
import 'ikon.dart';
import 'kabartma.dart';
import 'parca.dart';

class Alan {
  Alan(this.ad, this.etiket, {this.tur = 'yazi', this.deger, this.gerekli = true, this.secenek, this.enCok, this.goster, this.istege = true});
  final String ad, etiket, tur; // yazi, eposta, tel, sayi, metin, gun, saat, secim, coklu, kutu, dosya, not
  dynamic deger;
  final bool gerekli, istege; // istege: boş geçilebilen alanda bunu yazar, sayfa bunu zaten söylüyorsa kapatılır
  final Map<String, String>? secenek;
  final int? enCok;
  final bool Function(Map<String, dynamic> v)? goster;
}

// Uyarı alanın içinde durur: boşsa etiketin yerinde, doluysa yazının üstünde. Ekran kaymaz.
InputDecoration _sus(String etiket, {Widget? on, Widget? son, bool cok = false, bool sade = false, String? hata, bool bos = true}) {
  final ustte = !sade || (hata != null && !bos);
  return InputDecoration(
      label: ustte ? (hata == null ? Text(etiket, maxLines: 1, overflow: TextOverflow.ellipsis) : AlanIci(hata)) : null, hint: ustte ? null : hata == null ? Text(etiket, maxLines: 1, overflow: TextOverflow.ellipsis, style: tip(16, FontWeight.w400, yaziAcik)) : AlanIci(hata), prefixIcon: on, prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0), suffixIcon: son, isDense: true, alignLabelWithHint: cok, border: InputBorder.none, counterText: '',
      labelStyle: tip(16, hata == null ? FontWeight.w400 : w6, hata == null ? yaziAcik : kirmizi), floatingLabelStyle: tip(15, hata == null ? w5 : w6, hata == null ? yaziAcik : kirmizi), contentPadding: EdgeInsets.fromLTRB(on == null ? 20 : 0, !ustte ? 16 : cok ? 12 : 9, 16, !ustte ? 16 : cok ? 14 : 8),
    );
}
class AlanIci extends StatelessWidget {
  const AlanIci(this.metin, {super.key});
  final String metin;
  @override
  Widget build(BuildContext context) => Semantics(liveRegion: true, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(metin, maxLines: 1, style: const TextStyle(color: kirmizi, fontWeight: w6))));
}
final epostaMi = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

// Alanın başındaki simge: yanlışta kızarır
class _AlanSimge extends StatelessWidget {
  const _AlanSimge(this.simge, this.kotu);
  final String simge;
  final bool kotu;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(left: 19, right: 13), child: Ikon(simge, boy: 22, renk: kotu ? kirmizi : koyuYesil));
}

// Alanın altına inen kısa uyarı
class AlanUyari extends StatelessWidget {
  const AlanUyari(this.metin, {super.key, this.sol = 20});
  final String? metin;
  final double sol;
  @override
  Widget build(BuildContext context) => AnimatedSize(duration: const Duration(milliseconds: 220), curve: Curves.easeOut, alignment: Alignment.topLeft, child: metin == null ? const SizedBox(width: double.infinity) : SizedBox(width: double.infinity, child: Semantics(liveRegion: true, child: Padding(padding: EdgeInsets.fromLTRB(sol, 7, 12, 2), child: Text(metin!, style: tip(14, w6, kirmizi))))));
}

// Ayrı duran cam hap. Üstüne gelince kenarı yeşile, yanlışta kırmızıya döner.
class Giris extends StatefulWidget {
  const Giris({super.key, required this.etiket, required this.kalem, this.simge, this.tur = TextInputType.text, this.gizli = false, this.eylem = TextInputAction.next, this.bitince, this.dolgu, this.satir = 1, this.enCok, this.degisti, this.odak, this.sayisal = false, this.hata, this.sade = false});
  final String etiket;
  final TextEditingController kalem;
  final String? simge;
  final TextInputType tur;
  final bool gizli, sayisal, sade; // sade: etiket yalnız boşken görünür
  final String? hata;
  final TextInputAction eylem;
  final VoidCallback? bitince;
  final List<String>? dolgu;
  final int satir;
  final int? enCok;
  final ValueChanged<String>? degisti;
  final FocusNode? odak;
  @override
  State<Giris> createState() => _GirisState();
}

class _GirisState extends State<Giris> {
  late final _odak = widget.odak ?? FocusNode();
  late bool _gizli = widget.gizli;
  void _ciz() => setState(() {});
  @override
  void initState() { super.initState(); _odak.addListener(_ciz); }
  @override
  void dispose() { _odak.removeListener(_ciz); if (widget.odak == null) _odak.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: _odak.requestFocus,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180), constraints: const BoxConstraints(minHeight: 54), alignment: Alignment.centerLeft,
          decoration: widget.hata != null || _odak.hasFocus ? Kabartma(ust: const Color(0xFFFEFDFB), alt: const Color(0xFFF7F9F4), isik: widget.hata != null ? kirmizi : yesil, kenar: widget.hata != null ? kirmizi : yesil, r: 27) : const Kabartma.beyaz(r: 27),
          child: TextField(
            controller: widget.kalem, focusNode: _odak, obscureText: _gizli, keyboardType: widget.satir > 1 ? TextInputType.multiline : widget.tur, textInputAction: widget.satir > 1 ? TextInputAction.newline : widget.eylem,
            minLines: widget.satir > 1 ? widget.satir : null, maxLines: widget.satir > 1 ? 10 : 1, maxLength: widget.enCok, autofillHints: widget.dolgu, onChanged: widget.degisti, onSubmitted: (_) => widget.bitince?.call(),
            inputFormatters: widget.sayisal ? [FilteringTextInputFormatter.digitsOnly] : null, autocorrect: widget.tur == TextInputType.text && !widget.gizli, enableSuggestions: !widget.gizli,
            textCapitalization: widget.tur == TextInputType.name ? TextCapitalization.words : widget.tur == TextInputType.text ? TextCapitalization.sentences : TextCapitalization.none, scrollPadding: const EdgeInsets.all(110), style: tip(16.5, w5),
            decoration: _sus(widget.etiket, hata: widget.hata, bos: widget.kalem.text.isEmpty, cok: widget.satir > 1,
              sade: widget.sade, on: widget.simge == null ? null : _AlanSimge(widget.simge!, widget.hata != null),
              son: widget.gizli ? Yuvarlak('goz', etiket: c('Şifreyi göster'), zemin: Colors.transparent, renk: _gizli ? yaziAcik : yesil, dolu: !_gizli, basinca: () => setState(() => _gizli = !_gizli)) : widget.sade && widget.tur == TextInputType.emailAddress ? ListenableBuilder(listenable: widget.kalem, builder: (_, _) => AnimatedScale(scale: epostaMi.hasMatch(widget.kalem.text.trim()) ? 1 : 0, duration: const Duration(milliseconds: 240), curve: Curves.easeOutBack, child: Padding(padding: const EdgeInsets.only(right: 13), child: Align(widthFactor: 1, child: Container(width: 28, height: 28, alignment: Alignment.center, decoration: const Kabartma.nane(), child: const Ikon('tik', boy: 16, renk: gece)))))) : null),
          ),
        ),
      );
}

class Secici extends StatelessWidget {
  const Secici({super.key, required this.etiket, required this.metin, required this.simge, required this.basinca, this.hata});
  final String etiket, simge;
  final String? hata;
  final String? metin;
  final VoidCallback basinca;
  @override
  Widget build(BuildContext context) => Dokun(basinca: basinca, kucul: .985, etiket: '$etiket ${metin ?? ''}', child: Container(
        constraints: const BoxConstraints(minHeight: 54), padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6), decoration: hata == null ? const Kabartma.beyaz(r: 27) : const Kabartma(ust: Color(0xFFFEFDFB), alt: Color(0xFFF7F9F4), isik: kirmizi, kenar: kirmizi, r: 27),
        child: Row(children: [
          Expanded(child: metin == null ? Text(hata ?? etiket, style: tip(16, hata == null ? FontWeight.w400 : w6, hata == null ? yaziAcik : kirmizi)) : Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [Text(etiket, maxLines: 1, overflow: TextOverflow.ellipsis, style: tip(12, w5, yaziAcik)), Text(metin!, maxLines: 2, overflow: TextOverflow.ellipsis, style: tip(16.5, w5))])),
          const SizedBox(width: 10), Transform.rotate(angle: simge == 'ok' ? 1.5708 : 0, child: Ikon(simge, boy: simge == 'ok' ? 17 : 22, renk: yesil)),
        ]),
      ));
}

class Isaret extends StatelessWidget {
  const Isaret({super.key, required this.metin, required this.acik, required this.degis, this.hata, this.bag, this.baginca});
  final String metin;
  final bool acik;
  final ValueChanged<bool> degis;
  final String? hata, bag; // bag: yazının sonundaki bağlantı
  final VoidCallback? baginca;
  @override
  Widget build(BuildContext context) => Semantics(checked: acik, child: Dokun(basinca: () { titre(); degis(!acik); }, kucul: .99, child: Padding(padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        AnimatedContainer(duration: const Duration(milliseconds: 180), width: 26, height: 26, alignment: Alignment.center, decoration: BoxDecoration(color: acik ? yesil : const Color(0xCCFFFFFF), borderRadius: BorderRadius.circular(9), border: Border.all(color: hata != null ? kirmizi : acik ? yesil : const Color(0xFF66716A), width: 1.7)),
            child: AnimatedScale(scale: acik ? 1 : 0, duration: const Duration(milliseconds: 220), curve: Curves.easeOutBack, child: const Ikon('tik', boy: 15, renk: Colors.white))),
        const SizedBox(width: 12), Expanded(child: Padding(padding: const EdgeInsets.only(top: 3), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text.rich(TextSpan(text: metin, style: tip(14.5, FontWeight.w400, yaziAcik, 1.4), children: [if (bag != null) WidgetSpan(alignment: PlaceholderAlignment.baseline, baseline: TextBaseline.alphabetic, child: Dokun(basinca: baginca, child: Text(' $bag', style: tip(14.5, w7, yazi, 1.4))))])), AlanUyari(hata, sol: 0)]))),
      ]))));
}

// Alttan açılan pencere
Future<T?> pencere<T>(Widget Function(BuildContext) icerik) {
  odakBirak();
  return showModalBottomSheet<T>(
      context: gezgin.currentContext!, isScrollControlled: true, useSafeArea: true, backgroundColor: Colors.transparent, barrierColor: const Color(0x8A141B17), elevation: 0,
      sheetAnimationStyle: const AnimationStyle(duration: Duration(milliseconds: 420), curve: egri, reverseDuration: Duration(milliseconds: 260), reverseCurve: Curves.easeIn),
      builder: (b) => Padding(padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(b).bottom), child: Container(
        decoration: const BoxDecoration(color: kum, borderRadius: BorderRadius.vertical(top: Radius.circular(32))), clipBehavior: Clip.antiAlias,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 44, height: 5, margin: const EdgeInsets.only(top: 12, bottom: 6), decoration: BoxDecoration(color: const Color(0xFFCBC5B4), borderRadius: BorderRadius.circular(3))),
          Flexible(child: GestureDetector(behavior: HitTestBehavior.translucent, onTap: odakBirak, child: icerik(b))),
        ]),
      )),
    );
}

class PencereBasi extends StatelessWidget {
  const PencereBasi(this.baslik, {super.key, this.alt, this.kisi});
  final String baslik;
  final String? alt;
  final Widget? kisi;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.fromLTRB(kenar, 14, kenar, 16), child: Row(children: [
        if (kisi != null) ...[kisi!, const SizedBox(width: 14)],
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Semantics(header: true, child: Text(baslik, style: tip(22, w7))), if (alt != null) Text(alt!, style: tip(14.5, FontWeight.w400, yaziAcik))])),
      ]));
}

// Seçim penceresi. Uzun listelerde arama kutusu çıkar.
Future<String?> secimSor(String baslik, Map<String, String> secenek, [String? secili]) => pencere<String>((b) => _Secim(baslik, secenek, secili));
class _Secim extends StatefulWidget {
  const _Secim(this.baslik, this.secenek, this.secili);
  final String baslik;
  final Map<String, String> secenek;
  final String? secili;
  @override
  State<_Secim> createState() => _SecimState();
}

class _SecimState extends State<_Secim> {
  final _ara = TextEditingController();
  @override
  void dispose() { _ara.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    final k = sade(_ara.text.trim()), l = widget.secenek.entries.where((e) => k.isEmpty || sade(e.value).contains(k)).toList();
    return Column(mainAxisSize: MainAxisSize.min, children: [
      PencereBasi(widget.baslik),
      if (widget.secenek.length > 9) Padding(padding: const EdgeInsets.fromLTRB(kenar, 0, kenar, 8), child: Giris(etiket: c('Listede ara'), kalem: _ara, simge: 'ara', degisti: (_) => setState(() {}))),
      Flexible(child: ListView(shrinkWrap: true, padding: EdgeInsets.fromLTRB(12, 0, 12, MediaQuery.paddingOf(context).bottom + 16), children: [
        for (final e in l) Dokun(basinca: () { titre(); Navigator.pop(context, e.key); }, secili: e.key == widget.secili, kucul: .985, child: Container(
          margin: const EdgeInsets.symmetric(vertical: 2), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15), decoration: BoxDecoration(color: e.key == widget.secili ? soluk : Colors.transparent, borderRadius: BorderRadius.circular(18)),
          child: Row(children: [Expanded(child: Text(e.value, style: tip(16.5, e.key == widget.secili ? w6 : w5))), if (e.key == widget.secili) const Ikon('tik', boy: 18, renk: koyuYesil)]),
        )),
      ])),
    ]);
  }
}

// Takvim. Üstteki yazıya dokununca yıl seçilir, doğum tarihi böyle çabuk bulunur.
Future<DateTime?> gunSor(String baslik, {DateTime? secili, bool gecmis = false}) => pencere<DateTime>((b) => _Takvim(baslik, secili, gecmis));
class _Takvim extends StatefulWidget {
  const _Takvim(this.baslik, this.secili, this.dogum);
  final String baslik;
  final DateTime? secili;
  final bool dogum;
  @override
  State<_Takvim> createState() => _TakvimState();
}

class _TakvimState extends State<_Takvim> {
  late DateTime _ay = widget.secili ?? (widget.dogum ? DateTime(DateTime.now().year - 25) : DateTime.now());
  late DateTime? _gun = widget.secili;
  late bool _yil = widget.dogum && widget.secili == null;
  @override
  Widget build(BuildContext context) {
    final bugun = DateTime.now(), bos = DateTime(_ay.year, _ay.month).weekday - 1, kac = DateTime(_ay.year, _ay.month + 1, 0).day, yillar = [for (var y = widget.dogum ? bugun.year - 14 : bugun.year + 6; y >= (widget.dogum ? bugun.year - 80 : bugun.year - 6); y--) y];
    Widget hucre(String s, bool secili, VoidCallback f, {bool bu = false}) => Dokun(basinca: f, secili: secili, kucul: .9, child: Container(alignment: Alignment.center, margin: const EdgeInsets.all(2), decoration: BoxDecoration(color: secili ? yesil : Colors.transparent, shape: _yil ? BoxShape.rectangle : BoxShape.circle, borderRadius: _yil ? BorderRadius.circular(16) : null, border: bu && !secili ? Border.all(color: orta, width: 1.5) : null), child: Text(s, style: tip(16, secili || bu ? w7 : w5, secili ? Colors.white : yazi))));
    return Padding(padding: EdgeInsets.fromLTRB(kenar, 0, kenar, MediaQuery.paddingOf(context).bottom + 16), child: Column(mainAxisSize: MainAxisSize.min, children: [
      Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Align(alignment: Alignment.centerLeft, child: Text(widget.baslik, style: tip(22, w7)))),
      Row(children: [
        Expanded(child: Dokun(basinca: () => setState(() => _yil = !_yil), child: Row(children: [Flexible(child: Text(_yil ? '${_ay.year}' : '${ayYalinAd[dil]![_ay.month - 1]} ${_ay.year}', style: tip(17, w6))), const SizedBox(width: 8), AnimatedRotation(turns: _yil ? -.25 : .25, duration: const Duration(milliseconds: 220), child: const Ikon('ok', boy: 15, renk: yesil))]))),
        if (!_yil) ...[Yuvarlak('geri', etiket: c('Önceki ay'), zemin: Colors.white, renk: yazi, boy: 44, basinca: () => setState(() => _ay = DateTime(_ay.year, _ay.month - 1))), const SizedBox(width: 8), Yuvarlak('ok', etiket: c('Sonraki ay'), zemin: Colors.white, renk: yazi, boy: 44, basinca: () => setState(() => _ay = DateTime(_ay.year, _ay.month + 1)))],
      ]),
      const SizedBox(height: 10),
      SizedBox(height: 316, child: _yil
          ? GridView.count(crossAxisCount: 4, childAspectRatio: 1.7, padding: EdgeInsets.zero, children: [for (final y in yillar) hucre('$y', y == _ay.year, () => setState(() { _ay = DateTime(y, _ay.month); _yil = false; }))])
          : Column(children: [
              Row(children: [for (final g in gunAd[dil]!) Expanded(child: Center(child: Text(g, style: tip(12.5, w6, yaziAcik))))]), const SizedBox(height: 6),
              Expanded(child: GridView.count(crossAxisCount: 7, physics: const NeverScrollableScrollPhysics(), padding: EdgeInsets.zero, childAspectRatio: (MediaQuery.sizeOf(context).width - 40) / 7 / 47, children: [
                for (var i = 0; i < bos; i++) const SizedBox(),
                for (var g = 1; g <= kac; g++) () { final t = DateTime(_ay.year, _ay.month, g); return hucre('$g', _gun != null && ayniGun(t, _gun!), () { titre(); setState(() => _gun = t); }, bu: ayniGun(t, bugun)); }(),
              ])),
            ])),
      const SizedBox(height: 10),
      Dugme(_gun == null ? c('Tarih seçin') : gun(_gun), is_: _gun == null ? null : () => Navigator.pop(context, _gun)),
    ]));
  }
}

Future<Dosya?> dosyaSec({bool galeri = false}) async {
  final l = galeri ? await FilePicker.pickFiles(type: FileType.image) : await FilePicker.pickFiles(type: FileType.custom, allowedExtensions: ['pdf', 'doc', 'docx', 'jpg', 'jpeg', 'png']);
  return l.isEmpty ? null : hafiflet(Dosya(l.first.name, await l.first.xFile.readAsBytes()));
}

// Sunucu 10 MB'a kadar jpg ve png alır. Büyük ya da başka türdeki fotoğraf gönderilmeden önce küçük bir jpg olur.
const _enUzun = 2600;
Future<Dosya> hafiflet(Dosya d) async {
  final tur = d.ad.split('.').last.toLowerCase(), b = d.icerik is Uint8List ? d.icerik as Uint8List : Uint8List.fromList(d.icerik);
  if (['pdf', 'doc', 'docx'].contains(tur) || ['jpg', 'jpeg', 'png'].contains(tur) && b.length < 3 << 20) return d;
  try {
    final k = await ui.instantiateImageCodecWithSize(await ui.ImmutableBuffer.fromUint8List(b), getTargetSize: (w, h) { final o = _enUzun / (w > h ? w : h); return o < 1 ? ui.TargetImageSize(width: (w * o).round(), height: (h * o).round()) : const ui.TargetImageSize(); });
    final r = (await k.getNextFrame()).image, ham = (await r.toByteData())!, en = r.width, boy = r.height;
    r.dispose(); k.dispose();
    return Dosya('${d.ad.contains('.') ? d.ad.substring(0, d.ad.lastIndexOf('.')) : d.ad}.jpg', await compute(_jpg, (ham.buffer, en, boy)));
  } catch (_) { return d; } // açılamayan dosyanın yanıtını sunucu verir
}
Uint8List _jpg((ByteBuffer, int, int) r) => img.encodeJpg(img.Image.fromBytes(width: r.$2, height: r.$3, bytes: r.$1, numChannels: 4), quality: 86);

// Alanları gösterir, değerleri `deger` içinde toplar
class Form_ extends StatefulWidget {
  const Form_({super.key, required this.alanlar, required this.deger, this.degisti, this.hata = const {}});
  final Map<String, String> hata;
  final List<Alan> alanlar;
  final Map<String, dynamic> deger;
  final VoidCallback? degisti;
  @override
  State<Form_> createState() => _FormState();
}

class _FormState extends State<Form_> {
  final _kalem = <String, TextEditingController>{};
  Map<String, dynamic> get v => widget.deger;
  @override
  void initState() { super.initState(); for (final a in widget.alanlar) { v[a.ad] ??= a.deger; } }
  @override
  void dispose() { for (final k in _kalem.values) { k.dispose(); } super.dispose(); }
  // Eksik alan ekranın dışındaysa oraya kaydırır. Yazarken ekranı oynatmaz.
  final _yer = <String, GlobalKey>{};
  @override
  void didUpdateWidget(Form_ o) {
    super.didUpdateWidget(o);
    if (widget.hata.isEmpty || identical(widget.hata, o.hata)) return;
    final ilk = widget.alanlar.firstWhere((a) => widget.hata.containsKey(a.ad)).ad;
    WidgetsBinding.instance.addPostFrameCallback((_) { if (FocusManager.instance.primaryFocus?.context?.widget is EditableText) return; final b = _yer[ilk]?.currentContext; if (b != null) Scrollable.ensureVisible(b, alignment: .3, duration: const Duration(milliseconds: 320), curve: egri); });
  }
  void _yaz(String ad, dynamic d) { setState(() => v[ad] = d); widget.degisti?.call(); }

  Widget _alan(Alan a) => Butun(pay: a.tur == 'bas' ? 60 : 0, child: _alanIci(a));
  Widget _alanIci(Alan a) {
    switch (a.tur) {
      case 'not': return Padding(padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2), child: Text(a.etiket, style: tip(14, FontWeight.w400, yaziAcik)));
      case 'bas': return Padding(padding: const EdgeInsets.only(top: 14, bottom: 2), child: Text(a.etiket, style: tip(19, w7)));
      case 'kutu': return Isaret(metin: a.etiket, acik: v[a.ad] == true, degis: (b) => _yaz(a.ad, b));
      case 'secim': return Secici(etiket: a.etiket, metin: a.secenek![v[a.ad]], hata: widget.hata[a.ad], simge: 'ok', basinca: () async { final s = await secimSor(a.etiket, a.secenek!, v[a.ad]); if (s != null && mounted) _yaz(a.ad, s); });
      case 'dosya': return Secici(etiket: a.etiket, metin: (v[a.ad] as Dosya?)?.ad, hata: widget.hata[a.ad], simge: 'yukle', basinca: () async { final d = await dosyaSec(); if (d != null && mounted) _yaz(a.ad, d); });
      case 'gun' || 'saat':
        final t = tarih(v[a.ad]);
        return Secici(etiket: a.etiket, metin: t == null ? null : a.tur == 'gun' ? gun(t) : gunSaat(v[a.ad]), hata: widget.hata[a.ad], simge: 'takvim', basinca: () async {
          final g = await gunSor(a.etiket, secili: t, gecmis: a.ad == 'dogum');
          if (g == null || !mounted) return;
          if (a.tur == 'gun') { _yaz(a.ad, iso(g)); return; }
          final s = await saatSor(a.etiket);
          if (s != null && mounted) _yaz(a.ad, '${iso(g)}T$s');
        });
      case 'coklu':
        final secili = (v[a.ad] ??= <String>[]) as List;
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(a.etiket, style: tip(16, w6)), const SizedBox(height: 10), Wrap(spacing: 8, runSpacing: 8, children: [for (final e in a.secenek!.entries) Dokun(basinca: () { titre(); setState(() => secili.contains(e.key) ? secili.remove(e.key) : secili.add(e.key)); }, secili: secili.contains(e.key), child: Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9), decoration: BoxDecoration(color: secili.contains(e.key) ? yesil : Colors.white, borderRadius: BorderRadius.circular(20)), child: Text(e.value, style: tip(14, w5, secili.contains(e.key) ? Colors.white : yazi))))])]);
    }
    return Giris(
      hata: widget.hata[a.ad], etiket: a.gerekli || !a.istege ? a.etiket : '${a.etiket} (${c('isteğe bağlı')})', kalem: _kalem.putIfAbsent(a.ad, () => TextEditingController(text: '${v[a.ad] ?? ''}')), satir: a.tur == 'metin' ? 4 : 1, enCok: a.enCok ?? (a.tur == 'metin' ? 1000 : 200), sayisal: a.tur == 'sayi',
      tur: switch (a.tur) { 'eposta' => TextInputType.emailAddress, 'tel' => TextInputType.phone, 'sayi' => TextInputType.number, _ => a.ad == 'ad' ? TextInputType.name : TextInputType.text }, degisti: (s) { v[a.ad] = s; widget.degisti?.call(); },
    );
  }
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [for (final a in widget.alanlar) if (a.goster?.call(v) ?? true) Padding(padding: const EdgeInsets.only(bottom: 12), child: KeyedSubtree(key: _yer.putIfAbsent(a.ad, GlobalKey.new), child: _alan(a)))]);
}

// Boş ya da yanlış alanlar: alan adı ve yanında yazacak uyarı
Map<String, String> eksikler(List<Alan> alanlar, Map<String, dynamic> v) => {
      for (final a in alanlar) if (!['not', 'bas', 'kutu', 'coklu'].contains(a.tur) && (a.goster?.call(v) ?? true))
        if (a.gerekli && '${v[a.ad] ?? ''}'.trim().isEmpty) a.ad: ['secim', 'gun', 'saat', 'dosya'].contains(a.tur) ? c('Seçim yapın') : c('Bu alanı doldurun')
        else if (a.tur == 'eposta' && '${v[a.ad] ?? ''}'.trim().isNotEmpty && !epostaMi.hasMatch('${v[a.ad]}'.trim())) a.ad: c('Geçerli bir e-posta adresi yazın.'),
    };

// Pencerede form açar. gonder bitince pencere kapanır, sorun çıkarsa yazısı formda görünür.
Future<bool> formAc({required String baslik, String? alt, Widget? kisi, required String dugme, List<Alan> alanlar = const [], String? metin, bool olumsuz = false, required Future<void> Function(Map<String, dynamic> v) gonder}) async =>
    await pencere<bool>((b) => _FormPencere(baslik, alt, kisi, dugme, alanlar, metin, olumsuz, gonder)) ?? false;

class _FormPencere extends StatefulWidget {
  const _FormPencere(this.baslik, this.alt, this.kisi, this.dugme, this.alanlar, this.metin, this.olumsuz, this.gonder);
  final String baslik, dugme;
  final String? alt, metin;
  final Widget? kisi;
  final List<Alan> alanlar;
  final bool olumsuz;
  final Future<void> Function(Map<String, dynamic>) gonder;
  @override
  State<_FormPencere> createState() => _FormPencereState();
}

class _FormPencereState extends State<_FormPencere> {
  final _v = <String, dynamic>{};
  String? _uyari;
  Map<String, String> _hata = const {};
  Future<void> _gonder() async {
    FocusScope.of(context).unfocus();
    final e = eksikler(widget.alanlar, _v);
    setState(() { _uyari = null; _hata = e; });
    if (e.isNotEmpty) return;
    try {
      await widget.gonder({for (final x in _v.entries) if (x.value != null) x.key: x.value is String ? (x.value as String).trim() : x.value});
      await DugmeState.tikBekle();
      if (mounted) Navigator.pop(context, true);
    } on Hata catch (e) { if (mounted) setState(() => _uyari = e.mesaj); }
  }
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + 18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          PencereBasi(widget.baslik, alt: widget.alt, kisi: widget.kisi),
          Padding(padding: const EdgeInsets.symmetric(horizontal: kenar), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (widget.metin != null) Padding(padding: const EdgeInsets.only(bottom: 18), child: Text(widget.metin!, style: tip(15.5, FontWeight.w400, yaziAcik))),
            Form_(alanlar: widget.alanlar, deger: _v, hata: _hata, degisti: () { if (_hata.isNotEmpty) setState(() => _hata = eksikler(widget.alanlar, _v)); }),
            Uyari(_uyari), const SizedBox(height: 6),
            Dugme(widget.dugme, simge: widget.olumsuz ? 'kapat' : null, renk: widget.olumsuz ? kirmizi : yesil, is_: _gonder),
          ])),
        ]),
      );
}

class Uyari extends StatelessWidget {
  const Uyari(this.metin, {super.key});
  final String? metin;
  @override
  Widget build(BuildContext context) => AnimatedSize(duration: const Duration(milliseconds: 220), curve: Curves.easeOut, alignment: Alignment.topCenter, child: metin == null ? const SizedBox(width: double.infinity) : Semantics(liveRegion: true, child: Container(width: double.infinity, margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13), decoration: BoxDecoration(color: pembe, borderRadius: BorderRadius.circular(16)), child: Text(metin!, style: tip(14.5, w5, kirmizi)))));
}

Future<bool> eminMi(String baslik, String metin, Future<void> Function() is_, [String? dugme]) => formAc(baslik: baslik, metin: metin, dugme: dugme ?? baslik, olumsuz: true, gonder: (_) => is_());

// Üç noktadan açılan işlemler
Future<void> menuAc(String baslik, List<(String simge, String ad, VoidCallback is_, bool kotu)> l, {Widget? kisi}) async {
  final f = await pencere<VoidCallback>((b) => Column(mainAxisSize: MainAxisSize.min, children: [
        PencereBasi(baslik, kisi: kisi),
        Flexible(child: SingleChildScrollView(child: Column(children: [
          for (final (s, ad, is_, kotu) in l) Satir(bas: SizedBox(width: 34, height: 36, child: Center(child: Ikon(s, boy: 25, renk: kotu ? kirmizi : koyuYesil))), baslik: ad, basinca: () => Navigator.pop(b, is_)),
          SizedBox(height: MediaQuery.paddingOf(b).bottom + 16),
        ]))),
      ]));
  f?.call();
}

Future<String?> saatSor(String baslik) => pencere<String>((b) => _Saat(baslik));
class _Saat extends StatefulWidget {
  const _Saat(this.baslik);
  final String baslik;
  @override
  State<_Saat> createState() => _SaatState();
}

class _SaatState extends State<_Saat> {
  int _s = 9, _d = 0;
  Widget _teker(int kac, int adim, int ilk, ValueChanged<int> f) => SizedBox(width: 92, child: ListWheelScrollView.useDelegate(
        controller: FixedExtentScrollController(initialItem: ilk), itemExtent: 52, physics: const FixedExtentScrollPhysics(), diameterRatio: 1.6, onSelectedItemChanged: (i) { titre(); f((i % kac) * adim); },
        childDelegate: ListWheelChildLoopingListDelegate(children: [for (var i = 0; i < kac; i++) Center(child: Text('${i * adim}'.padLeft(2, '0'), style: tip(27, w6)))]),
      ));
  @override
  Widget build(BuildContext context) => Padding(padding: EdgeInsets.fromLTRB(kenar, 0, kenar, MediaQuery.paddingOf(context).bottom + 16), child: Column(mainAxisSize: MainAxisSize.min, children: [
        Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Align(alignment: Alignment.centerLeft, child: Text(widget.baslik, style: tip(22, w7)))),
        SizedBox(height: 208, child: Stack(alignment: Alignment.center, children: [
          Container(height: 56, width: 220, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22))),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [_teker(24, 1, _s, (v) => setState(() => _s = v)), Text(':', style: tip(27, w6)), _teker(12, 5, 0, (v) => setState(() => _d = v))]),
        ])),
        const SizedBox(height: 14),
        Dugme('${'$_s'.padLeft(2, '0')}:${'$_d'.padLeft(2, '0')}', is_: () => Navigator.pop(context, '${'$_s'.padLeft(2, '0')}:${'$_d'.padLeft(2, '0')}')),
      ]));
}
