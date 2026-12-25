// by-code yuEZ
// Her ekranda kullanılan küçük parçalar: dokunma, düğme, yuvarlak düğme, yüz, etiket, liste satırı, bildirim yazısı.
import 'dart:async';
import 'package:flutter/material.dart';
import '../arac.dart';
import '../sunucu.dart';
import '../tema.dart';
import 'damla.dart';
import 'ikon.dart';
import 'kabartma.dart';

final gezgin = GlobalKey<NavigatorState>();

// Basınca hafifçe küçülür
class Dokun extends StatefulWidget {
  const Dokun({super.key, required this.child, this.basinca, this.uzun, this.etiket, this.kucul = .97, this.secili});
  final Widget child;
  final VoidCallback? basinca, uzun;
  final String? etiket;
  final double kucul;
  final bool? secili;
  @override
  State<Dokun> createState() => _DokunState();
}

class _DokunState extends State<Dokun> {
  bool _basili = false;
  void _bas(bool b) { if (widget.basinca != null && b != _basili) setState(() => _basili = b); }
  @override
  Widget build(BuildContext context) => Semantics(
        button: widget.basinca != null, label: widget.etiket, selected: widget.secili, enabled: widget.basinca != null ? true : null, excludeSemantics: widget.etiket != null, onTap: widget.etiket != null ? widget.basinca : null,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque, onTap: widget.basinca, onLongPress: widget.uzun,
          onTapDown: (_) => _bas(true), onTapUp: (_) => _bas(false), onTapCancel: () => _bas(false),
          child: AnimatedScale(scale: _basili ? widget.kucul : 1, duration: Duration(milliseconds: _basili ? 90 : 240), curve: Curves.easeOut, child: widget.child),
        ),
      );
}

// Ana düğme. İş sürerken ortaya doğru daralır ve damlalar döner.
class Dugme extends StatefulWidget {
  const Dugme(this.yazisi, {super.key, required this.is_, this.simge, this.renk = yesil, this.yaziRengi = Colors.white, this.boy = 54, this.enAz = 0, this.ok = false});
  final String yazisi;
  final FutureOr<void> Function()? is_;
  final String? simge;
  final Color renk, yaziRengi;
  final double boy;
  final bool ok; // sağda ileri dairesi
  final int enAz; // bekleme en az bu kadar ms sürer, hareket yarım kalmaz
  @override
  State<Dugme> createState() => DugmeState();
}

class DugmeState extends State<Dugme> {
  bool _suruyor = false;
  Future<void> calis() async {
    if (_suruyor || widget.is_ == null) return;
    final sonuc = widget.is_!();
    if (sonuc is! Future<void>) return;
    final bekle = Timer(Duration(milliseconds: widget.enAz > 0 ? 0 : 160), () { if (mounted) setState(() => _suruyor = true); }), basla = DateTime.now();
    try { await sonuc; } finally {
      final kalan = widget.enAz - DateTime.now().difference(basla).inMilliseconds;
      if (kalan > 0) await Future.delayed(Duration(milliseconds: kalan));
      bekle.cancel();
      if (mounted) setState(() => _suruyor = false);
    }
  }
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, k) => Dokun(
        basinca: _suruyor || widget.is_ == null ? null : calis, etiket: widget.yazisi,
        child: Center(heightFactor: 1, child: AnimatedContainer(
          duration: const Duration(milliseconds: 380), curve: egri, height: widget.boy, width: _suruyor ? 92 : k.maxWidth, alignment: Alignment.center,
          decoration: Kabartma.renk(widget.is_ == null ? Color.lerp(widget.renk, soluk, .55)! : widget.renk),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child: _suruyor ? Damla(renk: widget.yaziRengi)
                : Stack(alignment: Alignment.center, children: [
                  if (widget.ok) Align(alignment: Alignment.centerRight, child: Container(width: widget.boy - 14, height: widget.boy - 14, margin: const EdgeInsets.only(right: 7), alignment: Alignment.center, decoration: const Kabartma(ust: Color(0x40FFFFFF), alt: Color(0x2BFFFFFF), isik: Color(0x59FFFFFF), kalin: 1, golge: null), child: Ikon('ok', boy: 18, renk: widget.yaziRengi))),
                  Padding(padding: EdgeInsets.symmetric(horizontal: widget.ok ? widget.boy : 14), child: FittedBox(fit: BoxFit.scaleDown, child: Row(mainAxisSize: MainAxisSize.min, children: [
                    if (widget.simge != null) ...[Ikon(widget.simge!, renk: widget.yaziRengi, boy: 22), const SizedBox(width: 10)],
                    Text(widget.yazisi, maxLines: 1, style: tip(16.5, w7, widget.yaziRengi)),
                  ]))),
                ]),
          ),
        )),
      ));
}

class Yuvarlak extends StatelessWidget {
  const Yuvarlak(this.simge, {super.key, required this.etiket, this.basinca, this.zemin = geceAcik, this.renk = Colors.white, this.boy = 48, this.sayi = 0, this.dolu = false});
  final String simge, etiket;
  final VoidCallback? basinca;
  final Color zemin, renk;
  final double boy;
  final int sayi;
  final bool dolu;
  @override
  Widget build(BuildContext context) => Dokun(
        basinca: basinca, etiket: sayi > 0 ? '$etiket, $sayi' : etiket, kucul: .9,
        child: Stack(clipBehavior: Clip.none, children: [
          Container(width: boy, height: boy, alignment: Alignment.center, decoration: zemin.a == 0 ? null : zemin == gece || zemin == geceAcik ? const Kabartma.koyu() : zemin == soluk || zemin == buz ? const Kabartma.simge() : zemin == Colors.white ? const Kabartma.beyaz() : Kabartma.renk(zemin), child: Ikon(simge, renk: zemin == soluk || zemin == buz ? yazi : renk, boy: boy * .46, dolu: dolu, cift: zemin == soluk || zemin == buz)),
          if (sayi > 0) Positioned(right: -2, top: -2, child: Sayi(sayi)),
        ]),
      );
}

class Sayi extends StatelessWidget {
  const Sayi(this.n, {super.key});
  final int n;
  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minWidth: 19), height: 19, padding: const EdgeInsets.symmetric(horizontal: 5), alignment: Alignment.center,
        decoration: BoxDecoration(color: const Color(0xFFD9422E), borderRadius: BorderRadius.circular(10)),
        child: Text(n > 99 ? '99+' : '$n', textScaler: TextScaler.noScaling, style: tip(11, w7, Colors.white, 1)),
      );
}

class Yuz extends StatelessWidget {
  const Yuz(this.ad, {super.key, this.boy = 50, this.halka = false});
  final String ad;
  final double boy;
  final bool halka;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(child: Container(
        width: boy, height: boy, alignment: Alignment.center,
        decoration: BoxDecoration(color: soluk, shape: BoxShape.circle, border: halka ? Border.all(color: orta, width: 2) : null),
        child: Text(bas(ad), textScaler: TextScaler.noScaling, style: tip(boy * .34, w7, koyuYesil, 1).copyWith(letterSpacing: -.3)),
      ));
}

// Uzun kelime ortasından bölünmez, sığacak kadar küçülür
class Kelimeli extends StatelessWidget {
  const Kelimeli(this.metin, {super.key, required this.stil, this.satir, this.ortada = false});
  final String metin;
  final TextStyle stil;
  final int? satir;
  final bool ortada;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, k) {
        var en = 1.0;
        for (final s in metin.split(RegExp(r'[\s\-/]+'))) { final y = TextPainter(text: TextSpan(text: '$s-', style: stil), textDirection: TextDirection.ltr, textScaler: MediaQuery.textScalerOf(context))..layout(); if (y.width > en) en = y.width; }
        final oran = (k.maxWidth / en).clamp(.7, 1.0);
        return Text(metin, maxLines: satir, overflow: satir == null ? null : TextOverflow.ellipsis, textAlign: ortada ? TextAlign.center : null, style: stil.copyWith(fontSize: stil.fontSize! * oran));
      });
}

class Etiket extends StatelessWidget {
  const Etiket(this.metin, {super.key, this.tur = ''});
  final String metin, tur; // tur: '', sari, kotu, bej
  @override
  Widget build(BuildContext context) {
    final (z, r) = switch (tur) { 'sari' => (sari, sariKoyu), 'kotu' => (pembe, kirmizi), 'bej' => (bej, yazi), _ => (const Color(0xB3FFFFFF), koyuYesil) };
    return Container(padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5), decoration: BoxDecoration(color: z, borderRadius: BorderRadius.circular(20)), child: Text(metin, maxLines: 1, overflow: TextOverflow.ellipsis, style: tip(12.5, w6, r, 1.25)));
  }
}

class Satir extends StatelessWidget {
  const Satir({super.key, required this.bas, required this.baslik, this.alt, this.sag, this.basinca, this.kalin = false, this.altSatir = 1});
  final Widget bas;
  final String baslik;
  final String? alt;
  final Widget? sag;
  final VoidCallback? basinca;
  final bool kalin;
  final int altSatir;
  @override
  Widget build(BuildContext context) {
    // Dar telefonda etiket adın yanında değil altında durur, ad kesilmez
    final altta = sag is Etiket && MediaQuery.sizeOf(context).width < 370;
    return Dokun(
        basinca: basinca, kucul: .985,
        child: Padding(padding: const EdgeInsets.symmetric(horizontal: kenar, vertical: 10), child: Row(children: [
          bas, const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(baslik, maxLines: 1, overflow: TextOverflow.ellipsis, style: tip(16.5, w6)),
            if (alt != null && alt!.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 2), child: Text(alt!, maxLines: altSatir, overflow: TextOverflow.ellipsis, style: tip(14, kalin ? w6 : FontWeight.w400, kalin ? yazi : yaziAcik))),
            if (altta) Padding(padding: const EdgeInsets.only(top: 6), child: sag),
          ])),
          if (sag != null && !altta) ...[const SizedBox(width: 10), ConstrainedBox(constraints: const BoxConstraints(maxWidth: 132), child: sag!)],
        ])),
      );
  }
}

class Bolum extends StatelessWidget {
  const Bolum(this.ad, {super.key, this.sag, this.basinca});
  final String ad;
  final String? sag;
  final VoidCallback? basinca;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(kenar, 24, kenar, 8),
        child: Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
          Expanded(child: Semantics(header: true, child: Text(ad, style: tip(20, w7)))),
          if (sag != null) Dokun(basinca: basinca, child: Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Text(sag!, style: tip(14.5, w6, yesil)))),
        ]),
      );
}

class Kart extends StatelessWidget {
  const Kart({super.key, required this.child, this.ic = const EdgeInsets.all(18), this.dis = const EdgeInsets.fromLTRB(kenar, 0, kenar, 12), this.basinca});
  final Widget child;
  final EdgeInsets ic, dis;
  final VoidCallback? basinca;
  @override
  Widget build(BuildContext context) {
    final k = Container(width: double.infinity, padding: ic, decoration: const Kabartma.beyaz(r: 28), child: child);
    return Padding(padding: dis, child: basinca == null ? k : Dokun(basinca: basinca, kucul: .985, child: k));
  }
}

class Bos extends StatelessWidget {
  const Bos(this.metin, {super.key, this.simge = 'basvurular'});
  final String metin, simge;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(horizontal: 44, vertical: 44), child: Column(children: [
        Container(width: 72, height: 72, alignment: Alignment.center, decoration: const BoxDecoration(color: buz, shape: BoxShape.circle), child: Ikon(simge, renk: yesil, boy: 32)),
        const SizedBox(height: 16), Text(metin, textAlign: TextAlign.center, style: tip(15.5, FontWeight.w400, yaziAcik)),
      ]));
}

// Yan yana seçenekler: seçilenin rengi parmağın gittiği yere kayar
class Bolmeli extends StatelessWidget {
  const Bolmeli({super.key, required this.secenek, required this.secili, required this.sec});
  final Map<String, String> secenek;
  final String secili;
  final ValueChanged<String> sec;
  @override
  Widget build(BuildContext context) {
    final n = secenek.length, i = secenek.keys.toList().indexOf(secili);
    return Container(
      height: 50, margin: const EdgeInsets.symmetric(horizontal: kenar), padding: const EdgeInsets.all(4), decoration: const Kabartma.cam(),
      child: Stack(children: [
        AnimatedAlign(alignment: Alignment(n < 2 ? 0 : i / (n - 1) * 2 - 1, 0), duration: const Duration(milliseconds: 340), curve: egri, child: FractionallySizedBox(widthFactor: 1 / n, heightFactor: 1, child: Container(decoration: Kabartma.renk(yesil)))),
        Row(children: [for (final e in secenek.entries) Expanded(child: Dokun(basinca: () { titre(); sec(e.key); }, secili: e.key == secili, child: Center(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 6), child: FittedBox(fit: BoxFit.scaleDown, child: Text(e.value, style: tip(14, w6, e.key == secili ? Colors.white : yaziAcik)))))))]),
      ]),
    );
  }
}

class Haplar extends StatelessWidget {
  const Haplar({super.key, required this.secenek, required this.secili, required this.sec});
  final Map<String, String> secenek;
  final String secili;
  final ValueChanged<String> sec;
  @override
  Widget build(BuildContext context) => SizedBox(height: 42, child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: kenar), children: [
        for (final e in secenek.entries) Padding(padding: const EdgeInsets.only(right: 8), child: Dokun(basinca: () { titre(); sec(e.key); }, secili: e.key == secili, child: AnimatedContainer(
          duration: const Duration(milliseconds: 220), padding: const EdgeInsets.symmetric(horizontal: 17), alignment: Alignment.center,
          decoration: e.key == secili ? Kabartma.renk(yesil, golgeli: false) : const Kabartma.beyaz(golge: null),
          child: Text(e.value, style: tip(14, w6, e.key == secili ? Colors.white : yazi)),
        ))),
      ]));
}

// Ekranın üstünden inen kısa bilgi yazısı
OverlayEntry? _haber;
void haber(String metin, {bool kotu = false, String? alt, String? simge, VoidCallback? basinca}) {
  final ust = gezgin.currentState?.overlay;
  if (ust == null) return;
  _haber?.remove();
  late final OverlayEntry e;
  void bitti() { if (_haber == e) { e.remove(); _haber = null; } }
  e = OverlayEntry(builder: (_) => _Haber(metin, kotu, bitti, alt, simge, basinca));
  _haber = e;
  ust.insert(e);
}

class _Haber extends StatefulWidget {
  const _Haber(this.metin, this.kotu, this.bitti, this.alt, this.simge, this.basinca);
  final String metin;
  final String? alt, simge;
  final VoidCallback? basinca;
  final bool kotu;
  final VoidCallback bitti;
  @override
  State<_Haber> createState() => _HaberState();
}

class _HaberState extends State<_Haber> with SingleTickerProviderStateMixin {
  late final _an = AnimationController(vsync: this, duration: const Duration(milliseconds: 320))..forward();
  late final Timer _sure = Timer(Duration(milliseconds: widget.kotu || widget.basinca != null ? 4600 : 2600), _git);
  @override
  void initState() { super.initState(); _sure.isActive; }
  Future<void> _git() async { if (mounted) { await _an.reverse(); widget.bitti(); } }
  @override
  void dispose() { _sure.cancel(); _an.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Positioned(
        left: kenar, right: kenar, top: MediaQuery.paddingOf(context).top + 10,
        child: SlideTransition(
          position: Tween(begin: const Offset(0, -1.8), end: Offset.zero).animate(CurvedAnimation(parent: _an, curve: egri)),
          child: GestureDetector(
            onTap: () { _git(); widget.basinca?.call(); }, onVerticalDragUpdate: (d) { if (d.delta.dy < -3) _git(); },
            child: Semantics(liveRegion: true, child: Center(child: Container(
              padding: const EdgeInsets.fromLTRB(10, 10, 20, 10), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28), boxShadow: golgeKoyu),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Container(width: 34, height: 34, alignment: Alignment.center, decoration: BoxDecoration(color: widget.kotu ? pembe : soluk, shape: BoxShape.circle), child: Ikon(widget.simge ?? (widget.kotu ? 'kapat' : 'tik'), boy: 17, renk: widget.kotu ? kirmizi : koyuYesil)),
                const SizedBox(width: 12), Flexible(child: DefaultTextStyle(style: tip(14.5, w6), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [Text(widget.metin), if (widget.alt != null) Text(widget.alt!, maxLines: 2, overflow: TextOverflow.ellipsis, style: tip(13.5, FontWeight.w400, yaziAcik))]))),
              ]),
            ))),
          ),
        ),
      );
}

// İşi yapar, sorun çıkarsa kullanıcıya söyler
Future<bool> dene(Future<void> Function() is_, [String? tamam]) async {
  try { await is_(); if (tamam != null) haber(c(tamam)); return true; } on Hata catch (e) { haber(e.mesaj, kotu: true); return false; }
}
