// by-code yuEZ
// Sürgü gibi kayan parçalar: uzayan mesaj düğmesi ve alt alta duran sayı satırları.
import 'package:flutter/material.dart';
import '../arac.dart';
import '../tema.dart';
import 'butun.dart';
import 'ikon.dart';
import 'kabartma.dart';
import 'parca.dart';

// Sağdaki cam düğme. Dokununca ya da sola çekince soldaki düğmenin üstüne uzar, sonra sayfası açılır.
class SurguluSatir extends StatefulWidget {
  const SurguluSatir({super.key, required this.sol, required this.simge, required this.yazisi, required this.ac, this.boy = 58});
  final Widget sol;
  final String simge, yazisi;
  final Future<void> Function() ac;
  final double boy;
  @override
  State<SurguluSatir> createState() => _SurguluState();
}

class _SurguluState extends State<SurguluSatir> with SingleTickerProviderStateMixin {
  late final _an = AnimationController(vsync: this, duration: const Duration(milliseconds: 340));
  bool _gidiyor = false;
  @override
  void dispose() { _an.dispose(); super.dispose(); }
  Future<void> _git() async {
    if (_gidiyor) return;
    _gidiyor = true;
    titre();
    _an.animateTo(1, curve: egri); // sayfa hemen istenir, düğme bu sırada uzar
    await widget.ac();
    await Future<void>.delayed(const Duration(milliseconds: 450)); // yeni sayfa üstünü örtene kadar açık kalır
    if (mounted) await _an.animateBack(0, curve: egri);
    _gidiyor = false;
  }
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, k) {
        final b = widget.boy, yol = k.maxWidth - b;
        return SizedBox(height: b, child: Stack(children: [
          Positioned(left: 0, top: 0, bottom: 0, width: yol - 10, child: widget.sol),
          AnimatedBuilder(animation: _an, builder: (_, _) {
            final t = _an.value;
            return Positioned(right: 0, top: 0, bottom: 0, width: b + yol * t, child: GestureDetector(
              onHorizontalDragUpdate: (d) { if (!_gidiyor) _an.value -= d.primaryDelta! / yol; },
              onHorizontalDragEnd: (d) { if (_gidiyor) return; _an.value > .35 || (d.primaryVelocity ?? 0) < -500 ? _git() : _an.animateBack(0, curve: egri); },
              child: Dokun(basinca: _git, etiket: widget.yazisi, kucul: .95, child: DecoratedBox(decoration: const Kabartma.nane(), child: Stack(children: [
                if (t > .3) Positioned.fill(child: Opacity(opacity: ((t - .3) / .5).clamp(0, 1), child: Center(child: Text(widget.yazisi, maxLines: 1, softWrap: false, overflow: TextOverflow.fade, style: tip(16.5, w6, koyuYesil))))),
                if (t > .5) Positioned(right: 0, width: b, top: 0, bottom: 0, child: Opacity(opacity: ((t - .5) * 2).clamp(0, 1), child: const Center(child: Ikon('ok', boy: 20, renk: koyuYesil)))),
                Positioned(left: 0, width: b, top: 0, bottom: 0, child: Center(child: Ikon(widget.simge, boy: b * .46, renk: koyuYesil))),
              ]))),
            ));
          }),
        ]));
      });
}

// Alt alta duran sayı satırı. Dokununca ya da çekince cam düğme sağa kayar, sonra sayfası açılır.
class SurguluKart extends StatefulWidget {
  const SurguluKart({super.key, required this.simge, required this.ad, required this.sayi, required this.ac, this.zemin = acik, this.renk = yazi});
  final String simge, ad;
  final int sayi;
  final VoidCallback ac;
  final Color zemin, renk;
  @override
  State<SurguluKart> createState() => _SurguluKartState();
}

class _SurguluKartState extends State<SurguluKart> with SingleTickerProviderStateMixin {
  late final _an = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
  static const _boy = 64.0, _top = 48.0, _pay = 8.0;
  bool _gidiyor = false;
  @override
  void dispose() { _an.dispose(); super.dispose(); }
  Future<void> _git() async {
    if (_gidiyor) return;
    _gidiyor = true;
    titre();
    _an.animateTo(1, curve: egri);
    widget.ac();
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (mounted) _an.value = 0;
    _gidiyor = false;
  }
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, k) {
        final yol = k.maxWidth - _top - 2 * _pay;
        return GestureDetector(
          onHorizontalDragUpdate: (d) { if (!_gidiyor) _an.value += d.primaryDelta! / yol; },
          onHorizontalDragEnd: (d) { if (_gidiyor) return; _an.value > .35 || (d.primaryVelocity ?? 0) > 500 ? _git() : _an.animateBack(0, curve: egri); },
          child: Dokun(basinca: _git, etiket: '${widget.ad}, ${widget.sayi}', kucul: .98, child: Container(
            height: _boy, decoration: Kabartma.kart(renk: widget.zemin, r: _boy / 2),
            child: AnimatedBuilder(animation: _an, builder: (_, _) {
              final t = _an.value, solan = (1 - t * 1.8).clamp(0.0, 1.0);
              return Stack(children: [
                Positioned(left: _pay, top: _pay, height: _top, width: _top + yol * t, child: DecoratedBox(decoration: BoxDecoration(color: Colors.white.withValues(alpha: .28 * t), borderRadius: BorderRadius.circular(_top / 2)))),
                Positioned.fill(left: _pay + _top + 14, right: 20, child: Opacity(opacity: solan, child: Row(children: [
                  Expanded(child: Text(widget.ad, maxLines: 1, overflow: TextOverflow.ellipsis, style: tip(16.5, w6, widget.renk))),
                  const SizedBox(width: 10), Text('${widget.sayi}', style: tip(23, w7, widget.renk, 1.1)), const SizedBox(width: 12), Ikon('ok', boy: 18, renk: widget.renk),
                ]))),
                Positioned(left: _pay + yol * t, top: _pay, width: _top, height: _top, child: DecoratedBox(decoration: const Kabartma.nane(), child: Center(child: Ikon(widget.simge, boy: 24, renk: koyuYesil)))),
              ]);
            }),
          )),
        );
      });
}

// Uzun listede ilk satırlar durur, kalanı düğmeyle açılır
class AcilanSatirlar extends StatefulWidget {
  const AcilanSatirlar(this.satirlar, {super.key, this.ilk = 4});
  final List<Widget> satirlar;
  final int ilk;
  @override
  State<AcilanSatirlar> createState() => _AcilanState();
}

class _AcilanState extends State<AcilanSatirlar> {
  bool _acik = false;
  @override
  Widget build(BuildContext context) {
    final l = widget.satirlar, uzun = l.length > widget.ilk + 1;
    return Padding(padding: const EdgeInsets.symmetric(horizontal: kenar), child: Column(children: [
      AnimatedSize(duration: const Duration(milliseconds: 320), curve: egri, alignment: Alignment.topCenter, clipBehavior: Clip.none, child: Column(children: [
        for (final (i, w) in (uzun && !_acik ? l.take(widget.ilk) : l).indexed) Butun(child: Padding(padding: EdgeInsets.only(top: i == 0 ? 0 : 10), child: w)),
      ])),
      if (uzun) Butun(child: Dokun(basinca: () { titre(); setState(() => _acik = !_acik); }, child: Padding(padding: const EdgeInsets.fromLTRB(20, 16, 20, 6), child: Row(mainAxisSize: MainAxisSize.min, children: [
        Text(_acik ? c('Daha az göster') : c('Bütün adımlar'), style: tip(15, w6, koyuYesil)), const SizedBox(width: 6),
        AnimatedRotation(turns: _acik ? -.25 : .25, duration: const Duration(milliseconds: 320), curve: egri, child: const Ikon('ok', boy: 15, renk: koyuYesil)),
      ])))),
    ]));
  }
}
