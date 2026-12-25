// by-code yuEZ
// Ekranın altına tam sığmayan satır yarım görünmez, yer açılınca bütün halde belirir. Üst çubuğun altında da böyledir.
// Kart da son görünen satırında biter, menünün arkasına sarkmaz.
import 'dart:math';
import 'package:flutter/material.dart';
import '../tema.dart';

// Sayfa, satırların en fazla nereye kadar inebileceğini buradan bildirir
class ButunSinir extends InheritedWidget {
  const ButunSinir({super.key, required this.kok, required this.ust, required this.alt, required this.enBoy, required this.olc, required this.bloklar, required super.child});
  final GlobalKey kok;
  final double ust, alt, enBoy; // enBoy: bundan uzun parçanın ilk iki satırı sığınca görünür
  final Listenable olc;
  final Set<ButunState> bloklar; // başlık, altındaki parçayla birlikte görünsün diye
  @override
  bool updateShouldNotify(ButunSinir o) => o.ust != ust || o.alt != alt || o.enBoy != enBoy || o.olc != olc;
}

class Butun extends StatefulWidget {
  const Butun({super.key, required this.child, this.pay = 0});
  final Widget child;
  final double pay; // başlık: altındaki parça görünmeden görünmez, parça bulunamazsa bu kadar yer ister
  @override
  State<Butun> createState() => ButunState();
}

class ButunState extends State<Butun> {
  ButunSinir? _s;
  KartZeminState? _kart; // içinde durduğu kart
  KartZeminState? ic; // içindeki kart
  bool? _gor;
  void _olc() => _kart != null ? _kart!.bak() : bak();
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final s = context.dependOnInheritedWidgetOfExactType<ButunSinir>();
    _kart = context.findAncestorStateOfType<KartZeminState>();
    if (s?.olc != _s?.olc) { _s?.olc.removeListener(bak); if (_kart == null) s?.olc.addListener(bak); }
    _s = s;
    _kart?.satirlar.add(this);
    if (_kart == null && widget.pay == 0) s?.bloklar.add(this);
    WidgetsBinding.instance.addPostFrameCallback((_) { if (mounted) _olc(); });
  }
  @override
  void dispose() { _s?.olc.removeListener(bak); _s?.bloklar.remove(this); _kart?.satirlar.remove(this); super.dispose(); }
  RenderBox? get kutu { final k = mounted ? context.findRenderObject() : null; return k is RenderBox && k.attached && k.hasSize ? k : null; }
  // Görünmek için üst kenarından aşağı kaç piksel gerektiği
  double _ister(RenderBox k) => k.size.height <= _s!.enBoy ? k.size.height : ic?.ikiSatir() ?? 84;
  void bak() {
    final k = kutu, kok = _s?.kok.currentContext?.findRenderObject();
    if (k == null || kok == null) return;
    double yer(RenderBox b) => b.localToGlobal(Offset.zero, ancestor: kok).dy;
    var son = yer(k) + _ister(k);
    if (widget.pay > 0) {
      var y = double.infinity;
      for (final b in _s!.bloklar) {
        final r = b.kutu;
        if (r == null || r.size.height < 1) continue;
        final u = yer(r);
        if (u >= son - 2 && u < y) { y = u; }
      }
      final alti = y.isFinite && y < son + 60 ? _s!.bloklar.where((b) => b.kutu != null && (yer(b.kutu!) - y).abs() < 1).map((b) => y + b._ister(b.kutu!)).reduce(max) : son + widget.pay;
      son = max(son, alti);
    }
    // Küçük satır üstteki çubuğun altında da yarım kalmaz
    final gor = son <= _s!.alt + .5 && (k.size.height > 130 || yer(k) >= _s!.ust - (widget.pay > 0 ? 28 : 9));
    if (gor != _gor) setState(() => _gor = gor);
  }
  @override
  Widget build(BuildContext context) {
    if (_s == null) return widget.child;
    final gor = _gor ?? false, sure = Duration(milliseconds: _gor == null ? 0 : 200);
    return IgnorePointer(ignoring: !gor, child: AnimatedSlide(offset: gor ? Offset.zero : const Offset(0, .12), duration: sure, curve: egri, child: AnimatedOpacity(opacity: gor ? 1 : 0, duration: sure, curve: Curves.easeOut, alwaysIncludeSemantics: true, child: widget.child)));
  }
}

// Kartın zemini. Satırlardan sığmayan varsa zemin son görünen satırın altında yuvarlanıp biter, kaydırdıkça uzar.
class KartZemin extends StatefulWidget {
  const KartZemin({super.key, required this.zemin, required this.ic, required this.child, this.sure = const Duration(milliseconds: 260)});
  final Decoration zemin;
  final EdgeInsets ic;
  final Duration sure;
  final Widget child;
  @override
  State<KartZemin> createState() => KartZeminState();
}

class KartZeminState extends State<KartZemin> {
  final satirlar = <ButunState>{};
  ButunSinir? _s;
  ButunState? _dis;
  double _kes = 0, _kesUst = 0; // zeminin alttan ve üstten kısalan payı
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final s = context.dependOnInheritedWidgetOfExactType<ButunSinir>();
    if (s?.olc != _s?.olc) { _s?.olc.removeListener(bak); s?.olc.addListener(bak); }
    _s = s;
    (_dis = context.findAncestorStateOfType<ButunState>())?.ic = this;
  }
  @override
  void dispose() { _s?.olc.removeListener(bak); if (_dis?.ic == this) _dis!.ic = null; super.dispose(); }
  RenderBox? get _kutu { final k = mounted ? context.findRenderObject() : null; return k is RenderBox && k.attached && k.hasSize ? k : null; }
  double _alt(ButunState b, RenderBox kok) { final r = b.kutu!; return r.localToGlobal(Offset(0, r.size.height), ancestor: kok).dy; }
  // Kartın görünmesi için ilk iki satırının sığması gerekir
  double? ikiSatir() {
    final k = _kutu;
    if (k == null) return null;
    final l = {for (final b in satirlar) if (b.kutu != null) _alt(b, k).roundToDouble()}.toList()..sort();
    return l.isEmpty ? null : l[min(1, l.length - 1)] + widget.ic.bottom;
  }
  void bak() {
    final k = _kutu;
    if (k == null || _s == null) return;
    for (final b in satirlar) { b.bak(); }
    final kok = _s!.kok.currentContext?.findRenderObject();
    if (kok == null) return;
    var kes = 0.0, kesUst = 0.0;
    final ust = k.localToGlobal(Offset.zero, ancestor: kok).dy, gorunen = [for (final b in satirlar) if (b.kutu != null && b._gor == true) b];
    if (gorunen.isNotEmpty && ust + k.size.height > _s!.alt + .5) kes = max(0, k.size.height - gorunen.map((b) => _alt(b, k)).reduce(max) - widget.ic.bottom);
    if (gorunen.isNotEmpty && ust < _s!.ust) kesUst = max(0, gorunen.map((b) => _alt(b, k) - b.kutu!.size.height).reduce(min) - min(widget.ic.top, 12));
    if ((kes - _kes).abs() > .5 || (kesUst - _kesUst).abs() > .5) setState(() { _kes = kes; _kesUst = kesUst; });
  }
  @override
  Widget build(BuildContext context) => Stack(children: [
        TweenAnimationBuilder<Offset>(tween: Tween(end: Offset(_kesUst, _kes)), duration: const Duration(milliseconds: 220), curve: egri, builder: (_, k, w) => Positioned(left: 0, right: 0, top: k.dx, bottom: k.dy, child: w!), child: AnimatedContainer(duration: widget.sure, curve: Curves.easeOut, decoration: widget.zemin)),
        Padding(padding: widget.ic, child: SizedBox(width: double.infinity, child: widget.child)),
      ]);
}

// Alttan açılan uzun pencere: içindekiler de kenarda yarım kalmaz
class ButunAlan extends StatefulWidget {
  const ButunAlan({super.key, required this.child, required this.alt});
  final Widget child;
  final double alt; // alttaki güvenli pay
  @override
  State<ButunAlan> createState() => _ButunAlanState();
}

class _ButunAlanState extends State<ButunAlan> {
  final _kok = GlobalKey(), _kay = ScrollController(), _bloklar = <ButunState>{};
  @override
  void dispose() { _kay.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, k) => ButunSinir(kok: _kok, ust: -1e4, alt: k.maxHeight - 6, enBoy: 1e4, olc: _kay, bloklar: _bloklar,
      child: SingleChildScrollView(key: _kok, controller: _kay, padding: EdgeInsets.only(bottom: widget.alt), child: widget.child)));
}
