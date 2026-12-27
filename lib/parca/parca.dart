// by-code yuEZ
// Her ekranda kullanılan küçük parçalar: dokunma, düğme, yuvarlak düğme, yüz, etiket, liste satırı, bildirim yazısı.
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../arac.dart';
import '../sunucu.dart';
import '../tema.dart';
import 'butun.dart';
import 'damla.dart';
import 'ikon.dart';
import 'hareket.dart';
import 'kabartma.dart';
export 'hareket.dart';
export 'yuz.dart';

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

// Ana düğme. Soldaki cam yuvarlak dokununca ya da çekince sürgü gibi sağa kayar, iş sürerse düğme ortaya daralır ve damlalar döner.
class Dugme extends StatefulWidget {
  const Dugme(this.yazisi, {super.key, required this.is_, this.simge, this.renk = yesil, this.yaziRengi = Colors.white, this.boy = 56, this.enAz = 0});
  final String yazisi;
  final FutureOr<void> Function()? is_;
  final String? simge;
  final Color renk, yaziRengi;
  final double boy;
  final int enAz; // bekleme en az bu kadar ms sürer, hareket yarım kalmaz
  @override
  State<Dugme> createState() => DugmeState();
}

class DugmeState extends State<Dugme> with SingleTickerProviderStateMixin {
  late final _an = AnimationController(vsync: this, duration: const Duration(milliseconds: 320));
  static const _pay = 7.0;
  bool _suruyor = false, _gidiyor = false, _surgulu = true;
  // İşin sonucu düğmenin kendisinde tik ve kısa yazıyla görünür
  static DugmeState? _suren;
  static const _tikSure = 750;
  String? _tik, _gorunen;
  int _sira = 0;
  DateTime _tikAn = DateTime.now();
  static bool sonuc(String metin) {
    final d = _suren;
    if (d == null || !d.mounted || !d._surgulu || metin.length > 36 || ModalRoute.of(d.context)?.isCurrent == false) return false;
    d.setState(() { d._tik = metin; d._tikAn = DateTime.now(); });
    return true;
  }
  // Pencere kapanmadan önce tikin görülmesi beklenir
  static Future<void> tikBekle() async { final d = _suren; if (d?._tik != null) await Future<void>.delayed(Duration(milliseconds: max(0, _tikSure - DateTime.now().difference(d!._tikAn).inMilliseconds))); }
  @override
  void dispose() { _an.dispose(); super.dispose(); }
  Future<void> calis() async {
    if (_gidiyor || widget.is_ == null) return;
    _gidiyor = true;
    titre();
    // İş hemen başlar, sürgü ona eşlik eder
    final kayma = _surgulu ? _an.animateTo(1, curve: egri).orCancel.catchError((_) {}) : Future<void>.value();
    _suren = this;
    try {
      final sonuc = widget.is_!();
      if (sonuc is Future<void>) { await _bekle(sonuc); } else {
        await kayma;
        if (mounted && ModalRoute.of(context)?.isCurrent == false) await Future<void>.delayed(const Duration(milliseconds: 200)); // açılan sayfa üstünü örter
      }
    } finally {
      _gidiyor = false;
      if (_suren == this) _suren = null;
      if (mounted) { if (_tik != null) setState(() => _tik = null); _an.animateBack(0, curve: egri); }
    }
  }
  Future<void> _bekle(Future<void> sonuc) async {
    final bekle = Timer(Duration(milliseconds: widget.enAz > 0 ? 0 : 160), () { if (mounted) setState(() => _suruyor = true); }), basla = DateTime.now();
    try { await sonuc; } finally {
      final kalan = widget.enAz - DateTime.now().difference(basla).inMilliseconds;
      if (kalan > 0) await Future.delayed(Duration(milliseconds: kalan));
      if (_suren == this) await tikBekle();
      bekle.cancel();
      if (mounted) setState(() => _suruyor = false);
    }
  }
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, k) {
        // Yan yana duran dar düğmede sürgüye yer yoktur, yalnız yazı kalır
        _surgulu = k.maxWidth >= 200;
        final top = widget.boy - 2 * _pay, yol = k.maxWidth - top - 2 * _pay, dar = k.maxWidth < 300, kapali = widget.is_ == null, kotu = widget.yaziRengi == kirmizi;
        final acikZemin = widget.renk.computeLuminance() > .4, simge = widget.simge ?? 'ok';
        // Her görünüşün anahtarı ayrıdır, hızlı geçişte iki görünüş birbirine karışmaz
        final gorunen = _tik != null ? 'tik' : _suruyor ? 'bekle' : _surgulu ? 'surgu' : 'yazi';
        if (gorunen != _gorunen) { _gorunen = gorunen; _sira++; }
        return GestureDetector(
          onHorizontalDragUpdate: !_surgulu || kapali ? null : (d) { if (!_gidiyor) _an.value += d.primaryDelta! / yol; },
          onHorizontalDragEnd: !_surgulu || kapali ? null : (d) { if (_gidiyor) return; _an.value > .35 || (d.primaryVelocity ?? 0) > 500 ? calis() : _an.animateBack(0, curve: egri); },
          child: Dokun(
            basinca: _suruyor || kapali ? null : calis, etiket: widget.yazisi,
            child: Center(heightFactor: 1, child: AnimatedContainer(
              duration: const Duration(milliseconds: 380), curve: egri, height: widget.boy, width: _suruyor && _tik == null ? 92 : k.maxWidth, alignment: Alignment.center,
              decoration: Kabartma.renk(kapali ? Color.lerp(widget.renk, soluk, .55)! : widget.renk),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: KeyedSubtree(key: ValueKey(_sira), child: _tik != null ? Padding(padding: const EdgeInsets.symmetric(horizontal: 18), child: Semantics(liveRegion: true, child: FittedBox(fit: BoxFit.scaleDown, child: Row(mainAxisSize: MainAxisSize.min, children: [TikCiz(boy: 22, renk: widget.yaziRengi, bekle: .2), const SizedBox(width: 10), Text(_tik!, maxLines: 1, style: tip(16.5, w7, widget.yaziRengi))]))))
                    : _suruyor ? Damla(renk: widget.yaziRengi)
                    : !_surgulu ? Padding(padding: const EdgeInsets.symmetric(horizontal: 14), child: FittedBox(fit: BoxFit.scaleDown, child: Text(widget.yazisi, maxLines: 1, style: tip(16.5, w7, widget.yaziRengi))))
                    : AnimatedBuilder(animation: _an, builder: (_, _) {
                        final t = _an.value;
                        return Stack(children: [
                          Positioned(left: _pay, top: _pay, height: top, width: top + yol * t, child: DecoratedBox(decoration: BoxDecoration(color: Colors.white.withValues(alpha: (acikZemin ? .5 : .2) * t), borderRadius: BorderRadius.circular(top / 2)))),
                          Positioned.fill(left: _pay + top + (dar ? 8 : 10), right: dar ? 16 : _pay + top + 10, child: Opacity(opacity: (1 - t * 1.8).clamp(0.0, 1.0), child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: Text(widget.yazisi, maxLines: 1, style: tip(16.5, w7, widget.yaziRengi)))))),
                          Positioned(left: _pay + yol * t, top: _pay, width: top, height: top, child: DecoratedBox(decoration: kotu ? const Kabartma.beyaz() : const Kabartma.nane(), child: Center(child: Ikon(simge, boy: top * (simge == 'ok' ? .42 : .5), renk: kotu ? kirmizi : koyuYesil)))),
                        ]);
                      })),
              ),
            )),
          ),
        );
      });
}

// Aç kapa düğmesi
class Salter extends StatelessWidget {
  const Salter(this.acik_, {super.key});
  final bool acik_;
  @override
  Widget build(BuildContext context) => Semantics(toggled: acik_, child: AnimatedContainer(
        duration: const Duration(milliseconds: 260), curve: egri, width: 52, height: 32, padding: const EdgeInsets.all(3), alignment: acik_ ? Alignment.centerRight : Alignment.centerLeft,
        decoration: BoxDecoration(color: acik_ ? yesil : const Color(0xFFD5DDD3), borderRadius: BorderRadius.circular(16)),
        child: Container(width: 26, height: 26, decoration: const Kabartma.beyaz(golge: BoxShadow(color: Color(0x33141B17), blurRadius: 4, offset: Offset(0, 2)))),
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
          Container(width: boy, height: boy, alignment: Alignment.center, decoration: zemin.a == 0 ? null : zemin == gece || zemin == geceAcik ? const Kabartma.koyu() : zemin == soluk || zemin == buz ? const Kabartma.nane() : zemin == Colors.white ? const Kabartma.beyaz() : Kabartma.renk(zemin), child: Ikon(simge, renk: zemin == soluk || zemin == buz ? koyuYesil : renk, boy: boy * .48, dolu: dolu)),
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
  const Etiket(this.metin, {super.key, this.tur = '', this.enAz = 0});
  final double enAz; // listede alt alta gelen etiketler aynı genişlikte durur
  final String metin, tur; // tur: '', sari, kotu, bej
  @override
  Widget build(BuildContext context) {
    final (ust, alt, r) = switch (tur) { 'sari' => (const Color(0xFFFFF7E2), const Color(0xFFF7DFA6), sariKoyu), 'kotu' => (const Color(0xFFFCEFEC), const Color(0xFFF3CFC8), kirmizi), 'bej' => (const Color(0xFFFAF6EB), const Color(0xFFE6DCC3), yazi), _ => (const Color(0xFFFDFEFC), const Color(0xFFDCEADE), koyuYesil) };
    // Durum değişince renk kayar, yeni yazı alttan gelir
    return AnimatedSize(duration: const Duration(milliseconds: 280), curve: egri, alignment: Alignment.centerRight, child: AnimatedContainer(
      duration: const Duration(milliseconds: 280), curve: egri, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), constraints: BoxConstraints(minWidth: enAz),
      decoration: Kabartma(ust: ust, alt: alt, isik: Colors.white, kenar: const Color(0xB3FFFFFF), r: 20, kalin: 1.2, golge: const BoxShadow(color: Color(0x1A2B3A30), blurRadius: 6, offset: Offset(0, 2))),
      child: AnimatedSwitcher(duration: const Duration(milliseconds: 280), switchInCurve: egri, layoutBuilder: (w, _) => w ?? const SizedBox(), transitionBuilder: (w, a) => FadeTransition(opacity: a, child: SlideTransition(position: Tween(begin: const Offset(0, .6), end: Offset.zero).animate(a), child: w)),
          child: Text(metin, key: ValueKey(metin), maxLines: 1, textAlign: TextAlign.center, overflow: TextOverflow.ellipsis, style: tip(12.5, w6, r, 1.25))),
    ));
  }
}

class Satir extends StatelessWidget {
  const Satir({super.key, required this.bas, required this.baslik, this.alt, this.sag, this.basinca, this.kalin = false, this.altSatir = 1, this.yan = kenar, this.ustte = false});
  final double yan;
  final bool ustte; // sağdaki parça adın hizasında başlar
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
    return Butun(child: Dokun(
        basinca: basinca, kucul: .985,
        child: Padding(padding: EdgeInsets.symmetric(horizontal: yan, vertical: 10), child: Row(crossAxisAlignment: ustte ? CrossAxisAlignment.start : CrossAxisAlignment.center, children: [
          bas, const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(baslik, maxLines: 2, overflow: TextOverflow.ellipsis, style: tip(16.5, w6)),
            if (alt != null && alt!.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 2), child: Text(alt!, maxLines: altSatir, overflow: TextOverflow.ellipsis, style: tip(14, kalin ? w6 : FontWeight.w400, kalin ? yazi : yaziAcik))),
            if (altta) Padding(padding: const EdgeInsets.only(top: 6), child: sag),
          ])),
          if (sag != null && !altta) ...[const SizedBox(width: 10), ConstrainedBox(constraints: const BoxConstraints(maxWidth: 132), child: sag!)],
        ])),
      ));
  }
}

class Simge extends StatelessWidget {
  const Simge(this.ad, {super.key, this.boy = 46});
  final String ad;
  final double boy;
  @override
  Widget build(BuildContext context) => Container(width: boy, height: boy, alignment: Alignment.center, decoration: const Kabartma.nane(), child: Ikon(ad, boy: boy * .5, renk: koyuYesil));
}

class Bolum extends StatelessWidget {
  const Bolum(this.ad, {super.key, this.sag, this.basinca});
  final String ad;
  final String? sag;
  final VoidCallback? basinca;
  @override
  Widget build(BuildContext context) => Butun(pay: 66, child: Padding(
        padding: sag == null ? const EdgeInsets.fromLTRB(kenar, 24, kenar, 8) : const EdgeInsets.fromLTRB(kenar, 17, kenar - 14, 1), // yanındaki yazı parmakla rahat basılacak kadar geniş
        child: Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
          Expanded(child: Semantics(header: true, child: Text(ad, style: tip(20, w7)))),
          if (sag != null) Dokun(basinca: basinca, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13), child: Text(sag!, style: tip(14.5, w6, yesil)))),
        ]),
      ));
}

class Kart extends StatelessWidget {
  const Kart({super.key, required this.child, this.ic = const EdgeInsets.all(18), this.dis = const EdgeInsets.fromLTRB(kenar, 0, kenar, 12), this.basinca});
  final Widget child;
  final EdgeInsets ic, dis;
  final VoidCallback? basinca;
  @override
  Widget build(BuildContext context) => Butun(child: Padding(padding: dis, child: YuksekKart(ic: ic, basinca: basinca, child: child)));
}

// Birkaç satırı tek kartta toplar
class SatirKarti extends StatelessWidget {
  const SatirKarti(this.satirlar, {super.key});
  final List<Widget> satirlar;
  @override
  Widget build(BuildContext context) => Butun(child: Padding(padding: const EdgeInsets.fromLTRB(kenar, 0, kenar, 8), child: YuksekKart(ic: const EdgeInsets.symmetric(vertical: 8), child: Column(children: satirlar))));
}

class Bos extends StatelessWidget {
  const Bos(this.metin, {super.key, this.simge = 'basvurular'});
  final String metin, simge;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(horizontal: 44, vertical: 44), child: Column(children: [
        Container(width: 72, height: 72, alignment: Alignment.center, decoration: const Kabartma.nane(), child: Ikon(simge, renk: yesil, boy: 32)),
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

class Haplar extends StatefulWidget {
  const Haplar({super.key, required this.secenek, required this.secili, required this.sec});
  final Map<String, String> secenek;
  final String secili;
  final ValueChanged<String> sec;
  @override
  State<Haplar> createState() => _HaplarState();
}

class _HaplarState extends State<Haplar> {
  final _yer = <String, GlobalKey>{};
  @override
  void initState() { super.initState(); _ortala(Duration.zero); }
  @override
  void didUpdateWidget(Haplar o) { super.didUpdateWidget(o); if (o.secili != widget.secili) _ortala(const Duration(milliseconds: 320)); }
  void _ortala(Duration s) => WidgetsBinding.instance.addPostFrameCallback((_) { final b = _yer[widget.secili]?.currentContext; if (b != null) Scrollable.of(b).position.ensureVisible(b.findRenderObject()!, alignment: .5, duration: s, curve: egri); });
  @override
  // Kenara gelen düğme kesilmez, yumuşakça kaybolur. Seçilen düğme ortaya kayar.
  Widget build(BuildContext context) => ShaderMask(
      blendMode: BlendMode.dstIn, shaderCallback: (r) => LinearGradient(colors: const [Color(0x00000000), Colors.black, Colors.black, Color(0x00000000)], stops: [0, kenar / r.width, 1 - 44 / r.width, 1]).createShader(r),
      child: SizedBox(height: 42, width: double.infinity, child: SingleChildScrollView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.only(left: kenar, right: 40), child: Row(children: [
        for (final e in widget.secenek.entries) Padding(key: _yer[e.key] ??= GlobalKey(), padding: const EdgeInsets.only(right: 8), child: Dokun(basinca: () { titre(); widget.sec(e.key); }, secili: e.key == widget.secili, child: AnimatedContainer(
          duration: const Duration(milliseconds: 220), padding: const EdgeInsets.symmetric(horizontal: 17), alignment: Alignment.center,
          decoration: e.key == widget.secili ? Kabartma.renk(yesil, golgeli: false) : const Kabartma.beyaz(golge: null),
          child: Text(e.value, style: tip(14, w6, e.key == widget.secili ? Colors.white : yazi)),
        ))),
      ]))));
}

// Kısa bilgi yazısı. Başkasından gelen haber yukarıdan iner. Kişinin kendi işinin sonucu düğmesinde, düğme yoksa menünün üstünde görünür.
OverlayEntry? _haber;
void haber(String metin, {bool kotu = false, bool gelen = false, String? alt, String? simge, VoidCallback? basinca}) {
  if (!gelen && !kotu && DugmeState.sonuc(metin)) return;
  final ust = gezgin.currentState?.overlay;
  if (ust == null) return;
  _haber?.remove();
  late final OverlayEntry e;
  void bitti() { if (_haber == e) { e.remove(); _haber = null; } }
  e = OverlayEntry(builder: (_) => _Haber(metin, kotu, gelen, bitti, alt, simge, basinca));
  _haber = e;
  ust.insert(e);
}

class _Haber extends StatefulWidget {
  const _Haber(this.metin, this.kotu, this.gelen, this.bitti, this.alt, this.simge, this.basinca);
  final String metin;
  final String? alt, simge;
  final VoidCallback? basinca;
  final bool kotu, gelen;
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
        left: kenar, right: kenar, top: widget.gelen ? MediaQuery.paddingOf(context).top + 10 : null, bottom: widget.gelen ? null : max(MediaQuery.viewInsetsOf(context).bottom + 14, MediaQuery.viewPaddingOf(context).bottom + 92),
        child: SlideTransition(
          position: Tween(begin: Offset(0, widget.gelen ? -1.8 : .7), end: Offset.zero).animate(CurvedAnimation(parent: _an, curve: egri)),
          child: FadeTransition(opacity: widget.gelen ? kAlwaysCompleteAnimation : _an, child: GestureDetector(
            onTap: () { _git(); widget.basinca?.call(); }, onVerticalDragUpdate: (d) { if (widget.gelen ? d.delta.dy < -3 : d.delta.dy > 3) _git(); },
            child: Semantics(liveRegion: true, child: Center(child: Container(
              padding: const EdgeInsets.fromLTRB(10, 10, 20, 10), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28), boxShadow: golgeKoyu),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Container(width: 34, height: 34, alignment: Alignment.center, decoration: widget.kotu ? const Kabartma.pembe() : const Kabartma.nane(), child: widget.simge == null && !widget.kotu ? const TikCiz(boy: 19, bekle: .3) : Ikon(widget.simge ?? 'kapat', boy: 17, renk: widget.kotu ? kirmizi : koyuYesil)),
                const SizedBox(width: 12), Flexible(child: DefaultTextStyle(style: tip(14.5, w6), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [Text(widget.metin), if (widget.alt != null) Text(widget.alt!, maxLines: 2, overflow: TextOverflow.ellipsis, style: tip(13.5, FontWeight.w400, yaziAcik))]))),
              ]),
            ))),
          )),
        ),
      );
}

// İşi yapar, sorun çıkarsa kullanıcıya söyler
Future<bool> dene(Future<void> Function() is_, [String? tamam]) async {
  try { await is_(); if (tamam != null) haber(c(tamam)); return true; } on Hata catch (e) { haber(e.mesaj, kotu: true); return false; }
}
