// by-code yuEZ
// Ekranın altına tam sığmayan satır yarım görünmez. Yer açılınca bütün halde belirir.
import 'package:flutter/material.dart';
import '../tema.dart';

// Sayfa, satırların en fazla nereye kadar inebileceğini buradan bildirir
class ButunSinir extends InheritedWidget {
  const ButunSinir({super.key, required this.kok, required this.alt, required this.enBoy, required this.olc, required super.child});
  final GlobalKey kok;
  final double alt, enBoy; // enBoy: bundan uzun parçanın ilk satırı sığınca görünür
  final Listenable olc;
  @override
  bool updateShouldNotify(ButunSinir o) => o.alt != alt || o.enBoy != enBoy || o.olc != olc;
}

class Butun extends StatefulWidget {
  const Butun({super.key, required this.child, this.pay = 0});
  final Widget child;
  final double pay; // altında ayrıca bu kadar yer isteyen başlıklar için
  @override
  State<Butun> createState() => _ButunState();
}

class _ButunState extends State<Butun> {
  ButunSinir? _s;
  bool? _gor;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final s = context.dependOnInheritedWidgetOfExactType<ButunSinir>();
    if (s?.olc != _s?.olc) { _s?.olc.removeListener(_bak); s?.olc.addListener(_bak); }
    _s = s;
    WidgetsBinding.instance.addPostFrameCallback((_) => _bak());
  }
  @override
  void dispose() { _s?.olc.removeListener(_bak); super.dispose(); }
  void _bak() {
    if (!mounted || _s == null) return;
    final k = context.findRenderObject(), kok = _s!.kok.currentContext?.findRenderObject();
    if (k is! RenderBox || !k.attached || !k.hasSize || kok == null) return;
    final h = k.size.height, gor = k.localToGlobal(Offset(0, (h > _s!.enBoy ? 84 : h) + widget.pay), ancestor: kok).dy <= _s!.alt + .5;
    if (gor != _gor) setState(() => _gor = gor);
  }
  @override
  Widget build(BuildContext context) {
    if (_s == null) return widget.child;
    final gor = _gor ?? false, sure = Duration(milliseconds: _gor == null ? 0 : 200);
    return IgnorePointer(ignoring: !gor, child: AnimatedSlide(offset: gor ? Offset.zero : const Offset(0, .12), duration: sure, curve: egri, child: AnimatedOpacity(opacity: gor ? 1 : 0, duration: sure, curve: Curves.easeOut, alwaysIncludeSemantics: true, child: widget.child)));
  }
}
