// by-code yuEZ
// Ekranların ortak iskeleti: koyu dalgalı üst alan, kaydırınca küçülüp çubuğa oturan başlık, aşağı çekince yenileme.
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../arac.dart';
import '../sunucu.dart';
import '../tema.dart';
import 'butun.dart';
import 'dalga.dart';
import 'damla.dart';
import 'firca.dart';
import 'parca.dart';

const dipPayi = 124.0; // alttaki menünün kapladığı yer

class Sayfa extends StatefulWidget {
  const Sayfa({super.key, required this.baslik, this.alt, this.ust, this.ustBoy = 0, this.baslikYeri = 2, this.ortada = false, this.baslikBoy = 36, this.sol, this.sag, this.tasma = 0, this.dalga = 24, this.kose = 0, required this.icerik, this.yenile, this.dip, this.dipte = 40, this.kaydirici, this.yan, this.yuz, this.iskelet = false});
  final Widget? yuz; // başlığın üstünde ortada duran büyük yuvarlak görsel
  final bool iskelet; // bilgi henüz gelmedi
  final Widget? yan; // başlığın sağ altındaki parça
  final String baslik;
  final String? alt; // başlığın altındaki küçük yazı
  final Widget? ust; // koyu alandaki ek parça, kaydırınca solar
  final double ustBoy, baslikYeri, baslikBoy, tasma, dalga, kose, dipte;
  final bool ortada; // profil ekranı
  final Widget? sol, sag, dip;
  final List<Widget> icerik;
  final Future<void> Function()? yenile;
  final ScrollController? kaydirici;
  @override
  State<Sayfa> createState() => _SayfaState();
}

class _SayfaState extends State<Sayfa> with SingleTickerProviderStateMixin {
  // İçerik ilk gelişinde alttan yükselip sırayla belirir
  late final _gir = AnimationController(vsync: this, duration: const Duration(milliseconds: 620))..forward();
  Widget _gelen(int i, Widget w) => AnimatedBuilder(key: w.key, animation: _gir, child: w, builder: (_, w) => SliverOpacity(opacity: Curves.easeOut.transform(((_gir.value - min(i, 6) * .07) / .5).clamp(0.0, 1.0)), sliver: w));
  @override
  void initState() { super.initState(); basaDon.addListener(_basa); _kay.addListener(_olcSonra); DalgaSaati.an.addListener(_aralikli); }
  // Satırların yeri kaydırınca, içerik değişince ve arada bir yeniden ölçülür
  final _kok = GlobalKey();
  final _olc = ValueNotifier(0);
  final _bloklar = <ButunState>{};
  bool _sirada = false;
  double _sonOlcum = 0;
  void _olcSonra() {
    if (_sirada) return;
    _sirada = true;
    WidgetsBinding.instance.addPostFrameCallback((_) { _sirada = false; if (mounted) _olc.value++; });
  }
  void _aralikli() { final s = DalgaSaati.an.value; if ((s - _sonOlcum).abs() > .25 && TickerMode.valuesOf(context).enabled) { _sonOlcum = s; _olcSonra(); } }
  void _basa() { if (mounted && _yer > 0 && TickerMode.valuesOf(context).enabled && ModalRoute.of(context)?.isCurrent != false) _kay.animateTo(0, duration: const Duration(milliseconds: 420), curve: egri); }
  @override
  void didUpdateWidget(Sayfa o) { super.didUpdateWidget(o); if (o.iskelet && !widget.iskelet) _gir.forward(from: 0); }
  late final _kay = widget.kaydirici ?? ScrollController();
  bool _yenileniyor = false, _elde = false;
  double get _yer => _kay.hasClients ? _kay.offset : 0;
  double get _bas => _kay.hasClients && _kay.position.hasContentDimensions ? min(_yer, _kay.position.maxScrollExtent) : 0; // sondaki esneme başlığı oynatmaz
  double _yol = 1;
  double get _alti => widget.kose != 0 ? 18 : 42; // yazıyla dalganın kenarı arası
  // Başlık yarı yolda kalmaz, hangi hale yakınsa ona oturur
  void _otur() {
    if (!mounted || !_kay.hasClients || _yer <= 1 || _yer >= _yol - 1 || _kay.position.maxScrollExtent < _yol) return;
    _kay.animateTo(_yer > _yol / 2 ? _yol : 0, duration: const Duration(milliseconds: 240), curve: egri);
  }

  Future<void> _tazele() async {
    if (_yenileniyor || widget.yenile == null) return;
    titre();
    setState(() => _yenileniyor = true);
    await Future.wait([widget.yenile!(), Future.delayed(const Duration(milliseconds: 500))]);
    if (mounted) setState(() => _yenileniyor = false);
  }

  bool _dinle(ScrollNotification n) {
    if (n.depth != 0 || n.metrics.axis != Axis.vertical) return false;
    if (n is ScrollUpdateNotification) {
      if (n.dragDetails != null) { _elde = true; } else if (_elde) { _elde = false; if (n.metrics.pixels < -78) _tazele(); }
    }
    if (n is ScrollEndNotification) WidgetsBinding.instance.addPostFrameCallback((_) => _otur());
    return false;
  }

  @override
  void dispose() { basaDon.removeListener(_basa); DalgaSaati.an.removeListener(_aralikli); _kay.removeListener(_olcSonra); _olc.dispose(); _gir.dispose(); if (widget.kaydirici == null) _kay.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final g = MediaQuery.sizeOf(context), guvenli = MediaQuery.paddingOf(context), olcek = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2);
    final cubuk = guvenli.top + 66, altYazi = (widget.alt ?? '').isNotEmpty;
    // Başlığın büyük halinin boyu ölçülür, uzunsa sığacak kadar küçülür
    final yaziBoya = Baslik(widget.baslik, widget.baslikBoy, olcek: olcek, ortada: widget.ortada);
    final sig = min(1.0, (g.width - 2 * kenar) / (yaziBoya.en + (yaziBoya.izli ? widget.baslikBoy * .6 : 0))), by = widget.baslik.isEmpty ? widget.baslikBoy * 2.54 : yaziBoya.yukseklik * sig;
    final boy = widget.baslikYeri + by + (altYazi ? 26 * olcek.scale(1) : 0) + widget.ustBoy + _alti, yol = max(1.0, boy - 14);
    _yol = yol;
    final geriVar = widget.sol == null && Navigator.canPop(context), sol = widget.sol ?? (geriVar ? Yuvarlak('geri', etiket: c('Geri'), basinca: () => Navigator.maybePop(context)) : null);

    // Büyük başlık içerikle birlikte yukarı çıkarken küçülüp solar, yerine çubuğun ortasında küçüğü belirir. Yüze ve düğmelere değmez.
    Widget baslik() {
      final t = (_bas / yol).clamp(0.0, 1.0), git = (_bas / (widget.baslikYeri + by * .62)).clamp(0.0, 1.0), s = sig * (1 - .16 * git), w = yaziBoya.en * s, h = yaziBoya.yukseklik * s;
      final gor = 1 - Curves.easeIn.transform(git), kucuk = egri.transform(((t - .5) / .34).clamp(0.0, 1.0));
      return Stack(children: [
        if (gor > 0) Positioned.fill(top: widget.ortada ? 0 : guvenli.top + 57, child: ClipRect(child: Stack(clipBehavior: Clip.none, children: [Positioned(
          left: widget.ortada ? (g.width - w) / 2 : kenar, top: cubuk + widget.baslikYeri + by - h - _yer - (widget.ortada ? 0 : guvenli.top + 57),
          child: TweenAnimationBuilder<double>(key: ValueKey(widget.baslik), tween: Tween(begin: 0, end: 1), duration: const Duration(milliseconds: 260), builder: (_, a, w) => Opacity(opacity: a * gor, child: w), child: Transform.scale(scale: s, alignment: Alignment.topLeft, child: Semantics(header: true, label: yaziBoya.metin, child: CustomPaint(size: Size(yaziBoya.en, yaziBoya.yukseklik), painter: _Yazi(yaziBoya, 1))))),
        )]))),
        if (kucuk > 0) Positioned(left: kenar + 58, right: kenar + 58, top: guvenli.top + 8 + 10 * (1 - kucuk), height: 48, child: ExcludeSemantics(child: Opacity(opacity: kucuk, child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: Text(yaziBoya.metin, maxLines: 1, style: tip(18, w7, Colors.white).copyWith(letterSpacing: -.4))))))),
      ]);
    }

    // Satırlar menünün, alttaki düğmenin ya da ekran kenarının üstünde biter
    final altPay = widget.dip != null ? guvenli.bottom + 76 : widget.dipte >= dipPayi ? max(guvenli.bottom, 8) + 78 + widget.dipte - dipPayi : guvenli.bottom + 6;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent, systemNavigationBarColor: Colors.transparent, systemNavigationBarIconBrightness: Brightness.dark),
      child: Scaffold(
        body: ButunSinir(kok: _kok, ust: cubuk, alt: g.height - altPay, enBoy: g.height * .24, olc: _olc, bloklar: _bloklar, child: Stack(key: _kok, children: [
          Positioned(top: 0, left: 0, right: 0, height: g.height, child: const Zemin()),
          Positioned.fill(child: RepaintBoundary(child: CustomPaint(painter: _Zemin(_kay, () => _yer, cubuk, boy + (_yenileniyor ? 46 : 0) + widget.tasma, yol, widget.dalga, widget.kose, false)))),
          Positioned.fill(child: NotificationListener<ScrollNotification>(
            onNotification: _dinle,
            child: CustomScrollView(
              controller: _kay, physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()), keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverToBoxAdapter(child: AnimatedContainer(
                  duration: const Duration(milliseconds: 260), curve: egri, height: cubuk + boy + (_yenileniyor ? 46 : 0), alignment: Alignment.bottomCenter,
                  child: AnimatedBuilder(animation: _kay, builder: (_, cocuk) => Opacity(opacity: (1 - _bas / yol * 3.6).clamp(0.0, 1.0), child: cocuk), child: Stack(children: [if (widget.yan != null) Positioned(right: kenar, bottom: _alti - 8, child: widget.yan!), Align(alignment: Alignment.bottomCenter, child: Padding(padding: EdgeInsets.only(bottom: _alti), child: Column(mainAxisSize: MainAxisSize.min, children: [
                    if (altYazi) AnimatedBuilder(animation: _kay, builder: (_, cocuk) => Opacity(opacity: (1 - _bas / 12).clamp(0.0, 1.0), child: cocuk), child: Container(height: 26 * olcek.scale(1), width: double.infinity, padding: EdgeInsets.only(left: kenar, right: widget.yan == null ? kenar : 104), alignment: widget.ortada ? Alignment.center : Alignment.centerLeft, child: Text(widget.alt!, maxLines: 1, overflow: TextOverflow.ellipsis, style: tip(15.5, FontWeight.w400, const Color(0xFFE3EAE4))))),
                    if (widget.ustBoy > 0) SizedBox(height: widget.ustBoy, child: widget.ust),
                  ]))), if (widget.yuz != null) Positioned(left: 0, right: 0, bottom: _alti + widget.ustBoy + 84, child: Center(child: widget.yuz!))])),
                )),
                if (widget.kose == 0) const SliverToBoxAdapter(child: SizedBox(height: 14)),
                SliverToBoxAdapter(child: AnimatedBuilder(animation: _gir, builder: (_, _) => SizedBox(height: 26 * (1 - egri.transform((_gir.value / .75).clamp(0.0, 1.0)))))),
                for (final (i, w) in widget.icerik.indexed) _gelen(i, w),
                // Sayfa biraz uzunsa boşluk eklenir ki başlık yarı yolda kalmasın
                SliverLayoutBuilder(builder: (context, k) {
                  final dip = widget.dipte + guvenli.bottom + MediaQuery.viewInsetsOf(context).bottom, fazla = k.precedingScrollExtent + dip - k.viewportMainAxisExtent;
                  return SliverToBoxAdapter(child: SizedBox(height: dip + (fazla > 0 && fazla < yol ? yol - fazla : 0)));
                }),
              ],
            ),
          )),
          // Çubuk en üstte durur, içerik altından geçer
          Positioned(top: 0, left: 0, right: 0, height: cubuk + 30, child: IgnorePointer(child: RepaintBoundary(child: CustomPaint(painter: _Zemin(_kay, () => _yer, cubuk, 0, yol, widget.dalga, widget.kose, true))))),
          AnimatedBuilder(animation: _kay, builder: (_, _) => Positioned.fill(child: IgnorePointer(child: Stack(children: [
                baslik(),
                Positioned(top: cubuk - 6 + max(0.0, -_yer - 40) * .4, left: 0, right: 0, child: Center(child: Opacity(opacity: _yenileniyor ? 1 : (-_yer / 78).clamp(0.0, 1.0), child: _yenileniyor || _yer < -8 ? const Damla(renk: acik) : const SizedBox()))),
              ])))),
          Positioned(top: guvenli.top + 8, left: kenar, right: kenar, height: 48, child: Row(children: [?sol, const Spacer(), ?widget.sag])),
          if (widget.dip != null) Positioned(left: 0, right: 0, bottom: 0, child: Container(
            padding: EdgeInsets.fromLTRB(kenar, 26, kenar, guvenli.bottom + 14),
            decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x00AFCDB5), Color(0xFFAFCDB5)], stops: [0, .24])), child: widget.dip,
          )),
        ])),
      ),
    );
  }
}

class _Yazi extends CustomPainter {
  _Yazi(this.y, this.iz);
  final Baslik y;
  final double iz;
  @override
  void paint(Canvas t, Size s) => y.ciz(t, iz: iz);
  @override
  bool shouldRepaint(_Yazi o) => o.y != y || o.iz != iz;
}

class _Zemin extends CustomPainter {
  _Zemin(this.kay, this.yer, this.cubuk, this.boy, this.yol, this.dalga, this.kose, this.cubukta) : super(repaint: Listenable.merge([kay, DalgaSaati.an]));
  final Listenable kay;
  final double Function() yer;
  final double cubuk, boy, yol, dalga, kose;
  final bool cubukta;
  @override
  void paint(Canvas t, Size s) {
    final z = DalgaSaati.an.value, y = yer(), k = (y / yol).clamp(0.0, 1.0), alt = cubukta ? cubuk : max(cubuk, cubuk + boy - y), tam = Size(s.width, s.height);
    if (cubukta && k < .5) return; // başlık büyükken altındaki koyu alan yeter
    t..save()..clipPath(koyuAlan(tam, alt, z, dalga: kose != 0 ? 0 : dalga * (1 - k * .62), kose: kose))..drawRect(Rect.fromLTWH(0, -200, s.width, s.height + 400), Paint()..color = gece);
    koseDalgasi(t, tam, z, boy: 146 * (1 - .42 * k) + min(40, max(0, -y) * .3));
    t.restore();
  }
  @override
  bool shouldRepaint(_Zemin o) => o.boy != boy || o.cubuk != cubuk || o.yol != yol;
}

// Sunucudan alınan bilgiler: eskisi hemen görünür, yenisi arkadan gelir.
final onbellek = <String, dynamic>{};
final yenileyici = ValueNotifier<int>(0);
final basaDon = ValueNotifier<int>(0); // açık olan sekmeye bir daha dokununca sayfa başa kayar
void yenileHepsi() => yenileyici.value++;

class Veriyle extends StatefulWidget {
  const Veriyle({super.key, required this.anahtar, required this.getir, required this.ciz, this.baslik = '', this.kose = 0, this.sol, this.sag, this.alt, this.dipte = 40, this.yuz, this.ustBoy = 118});
  final Widget? yuz; // kişi sayfasında bilgi beklenirken görünen yüz
  final double ustBoy;
  final String anahtar, baslik; // baslik boşsa bilgi gelince belirir
  final double kose, dipte;
  final Widget? sol, sag;
  final String? alt;
  final Future<dynamic> Function() getir;
  final Widget Function(BuildContext context, dynamic veri, Future<void> Function() yenile) ciz;
  @override
  State<Veriyle> createState() => _VeriyleState();
}

class _VeriyleState extends State<Veriyle> {
  dynamic _veri;
  String? _hata;
  int _no = 0;
  @override
  void initState() { super.initState(); _veri = onbellek[widget.anahtar]; _al(); yenileyici.addListener(_al); }
  @override
  void didUpdateWidget(Veriyle o) { super.didUpdateWidget(o); if (o.anahtar != widget.anahtar) { _veri = onbellek[widget.anahtar] ?? _veri; _al(); } }
  @override
  void dispose() { yenileyici.removeListener(_al); super.dispose(); }
  Future<void> _al() async {
    final bu = ++_no, a = widget.anahtar;
    try {
      final v = await widget.getir();
      onbellek[a] = v;
      if (mounted && bu == _no) setState(() { _veri = v; _hata = null; });
    } on Hata catch (e) {
      if (!mounted || bu != _no) return;
      if (_veri == null) { setState(() => _hata = e.mesaj); } else { haber(e.mesaj, kotu: true); }
    }
  }
  @override
  Widget build(BuildContext context) {
    if (_veri != null) return widget.ciz(context, _veri, _al);
    return Sayfa(iskelet: true, baslik: widget.baslik, alt: widget.alt, kose: widget.kose, sol: widget.sol, sag: widget.sag, dipte: widget.dipte,
        ortada: widget.yuz != null, baslikYeri: widget.yuz != null ? 77 : 2, baslikBoy: widget.yuz != null ? 25 : 36, ustBoy: widget.yuz != null ? widget.ustBoy : 0,
        yuz: widget.yuz, icerik: [
      if (_hata != null) SliverToBoxAdapter(child: Column(children: [Bos(_hata!, simge: 'ret'), Padding(padding: const EdgeInsets.symmetric(horizontal: 80), child: Dugme(c('Tekrar dene'), is_: _al, boy: 50))]))
      else const SliverToBoxAdapter(child: Iskelet()),
    ]);
  }
}

// Bilgi gelene kadar görünen boş satırlar. Kısa beklemede hiç görünmez.
class Iskelet extends StatelessWidget {
  const Iskelet({super.key});
  @override
  Widget build(BuildContext context) {
    Widget kutu(double w, double h, [double r = 8]) => Container(width: w, height: h, decoration: BoxDecoration(color: const Color(0x26526E58), borderRadius: BorderRadius.circular(r)));
    return TweenAnimationBuilder(tween: Tween(begin: 0.0, end: 1.0), duration: const Duration(milliseconds: 700), curve: const Interval(.35, 1), builder: (_, v, cocuk) => Opacity(opacity: v, child: cocuk), child: SingleChildScrollView(physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(kenar, 26, kenar, 0),
      child: Column(children: [for (var i = 0; i < 6; i++) Padding(padding: const EdgeInsets.only(bottom: 24), child: Row(children: [kutu(50, 50, 25), const SizedBox(width: 14), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [kutu(150.0 + (i * 37) % 60, 13), const SizedBox(height: 9), kutu(100.0 + (i * 53) % 70, 11)])]))]),
    ));
  }
}

// Satır sola çekilince arkasındaki düğmeler açılır. Aynı anda tek satır açık kalır.
typedef Eylem = (String simge, String etiket, Color renk, VoidCallback is_);
class Kaydir extends StatefulWidget {
  const Kaydir({super.key, required this.child, required this.eylemler});
  final Widget child;
  final List<Eylem> eylemler;
  @override
  State<Kaydir> createState() => _KaydirState();
}

class _KaydirState extends State<Kaydir> with SingleTickerProviderStateMixin {
  static _KaydirState? _acik;
  late final _an = AnimationController.unbounded(vsync: this);
  double get _tam => widget.eylemler.length * 78.0;
  void _git(double y, [double hiz = 0]) => _an.animateWith(Yay(_an.value, y, hiz));
  void _kapat() { _git(0); if (_acik == this) _acik = null; }
  @override
  void dispose() { if (_acik == this) _acik = null; _an.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    if (widget.eylemler.isEmpty) return widget.child;
    return GestureDetector(
      onHorizontalDragStart: (_) { if (_acik != this) _acik?._kapat(); _acik = this; },
      onHorizontalDragUpdate: (d) { var y = _an.value - d.primaryDelta!; if (y < 0) y = 0; if (y > _tam) y = _tam + (y - _tam) * .35; _an.value = y; },
      onHorizontalDragEnd: (d) { final h = -(d.primaryVelocity ?? 0), ac = h > 300 || (h > -300 && _an.value > _tam * .45); if (ac) { titre(); _git(_tam, h); } else { _kapat(); } },
      child: AnimatedBuilder(animation: _an, builder: (_, cocuk) => Stack(children: [
        if (_an.value > .5) Positioned(top: 4, bottom: 4, right: 0, width: max(_an.value, .1), child: ClipRect(child: Row(children: [
          for (final (s, e, r, f) in widget.eylemler) Expanded(child: Dokun(basinca: () { _kapat(); f(); }, etiket: e, kucul: .94, child: Container(
            margin: const EdgeInsets.only(right: 6), decoration: BoxDecoration(color: r, borderRadius: BorderRadius.circular(22)),
            child: OverflowBox(minWidth: 0, maxWidth: 74, child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Yuvarlak(s, etiket: e, zemin: Colors.transparent, boy: 34, dolu: true), Text(e, maxLines: 1, overflow: TextOverflow.ellipsis, style: tip(12, w6, Colors.white))])),
          ))),
        ]))),
        Transform.translate(offset: Offset(-_an.value, 0), child: GestureDetector(onTap: _an.value > 4 ? _kapat : null, child: AbsorbPointer(absorbing: _an.value > 4, child: cocuk))),
      ]), child: widget.child),
    );
  }
}

class Yay extends Simulation {
  Yay(double bas, this.son, double hiz) : _fark = bas - son, _hiz = hiz.clamp(-2500, 2500);
  final double son, _fark, _hiz;
  static const _k = 22.0; // kritik sönümlü yay
  @override
  double x(double t) => son + (_fark + (_hiz + _k * _fark) * t) * exp(-_k * t);
  @override
  double dx(double t) => (_hiz - _k * (_hiz + _k * _fark) * t) * exp(-_k * t);
  @override
  bool isDone(double t) => t > .1 && (x(t) - son).abs() < .3;
}

SliverToBoxAdapter kutu(Widget w) => SliverToBoxAdapter(child: w);
PageRoute<T> sayfaYolu<T>(Widget w) => _Yol<T>(w);
Future<T?> git<T>(Widget w) { odakBirak(); return gezgin.currentState!.push<T>(sayfaYolu(w)); }

// Yeni ekran sağdan kayar, iki telefonda da kenardan çekince geri döner
class _Yol<T> extends PageRoute<T> {
  _Yol(this.ekran);
  final Widget ekran;
  AnimationController? get kol => controller;
  @override
  bool get maintainState => true;
  @override
  bool get opaque => true;
  @override
  Color? get barrierColor => null;
  @override
  String? get barrierLabel => null;
  @override
  Duration get transitionDuration => const Duration(milliseconds: 360);
  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 300);
  @override
  Widget buildPage(BuildContext context, Animation<double> a, Animation<double> b) => ekran;
  @override
  Widget buildTransitions(BuildContext context, Animation<double> a, Animation<double> b, Widget child) {
    final parmakta = navigator!.userGestureInProgress;
    Animation<double> e(Animation<double> x) => parmakta ? x : CurvedAnimation(parent: x, curve: egri, reverseCurve: egri.flipped);
    return SlideTransition(
      position: Tween(begin: Offset.zero, end: const Offset(-.28, 0)).animate(e(b)),
      child: SlideTransition(position: Tween(begin: const Offset(1, 0), end: Offset.zero).animate(e(a)), child: DecoratedBox(decoration: const BoxDecoration(boxShadow: [BoxShadow(color: Color(0x2E000000), blurRadius: 30)]), child: _Kenar<T>(yol: this, child: child))),
    );
  }
}

class _Kenar<T> extends StatelessWidget {
  const _Kenar({required this.yol, required this.child});
  final _Yol<T> yol;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final an = yol.kol, w = MediaQuery.sizeOf(context).width;
    return Stack(children: [
      child,
      if (!yol.isFirst) Positioned(left: 0, top: 0, bottom: 0, width: 22, child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onHorizontalDragStart: (_) { if (yol.isCurrent && an!.isCompleted && yol.popDisposition == RoutePopDisposition.pop) yol.navigator!.didStartUserGesture(); },
        onHorizontalDragUpdate: (d) { if (yol.navigator!.userGestureInProgress) an!.value -= d.primaryDelta! / w; },
        onHorizontalDragCancel: () { if (yol.navigator?.userGestureInProgress ?? false) yol.navigator!.didStopUserGesture(); },
        onHorizontalDragEnd: (d) async {
          final g = yol.navigator!;
          if (!g.userGestureInProgress) return;
          final geri = (d.primaryVelocity ?? 0) > 500 || ((d.primaryVelocity ?? 0) > -500 && an!.value < .6);
          if (geri) { g.pop(); await an!.animateBack(0, duration: Duration(milliseconds: (260 * an.value).round() + 60), curve: Curves.easeOut).orCancel.catchError((_) {}); }
          else { await an!.animateTo(1, duration: const Duration(milliseconds: 220), curve: Curves.easeOut).orCancel.catchError((_) {}); }
          if (g.mounted) g.didStopUserGesture();
        },
      )),
    ]);
  }
}
