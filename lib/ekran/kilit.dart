// by-code yuEZ
// Kilit açıksa uygulama yüz tanımayla açılır. Bu ekran her şeyin üstünde durur.
import 'dart:math';
import 'package:flutter/material.dart';
import '../arac.dart';
import '../biyo.dart';
import '../oturum.dart';
import '../parca/dalga.dart';
import '../parca/hareket.dart';
import '../parca/ikon.dart';
import '../parca/kabartma.dart';
import '../parca/parca.dart';
import '../parca/yuz.dart';
import '../tema.dart';

class KilitEkrani extends StatefulWidget {
  const KilitEkrani({super.key});
  @override
  State<KilitEkrani> createState() => _KilitState();
}

class _KilitState extends State<KilitEkrani> with SingleTickerProviderStateMixin {
  late final _cik = AnimationController(vsync: this, duration: const Duration(milliseconds: 620));
  bool _soruyor = false, _tamam = false;
  @override
  void initState() { super.initState(); WidgetsBinding.instance.addPostFrameCallback((_) => _sor()); }
  @override
  void dispose() { _cik.dispose(); super.dispose(); }
  Future<void> _sor() async {
    if (_soruyor || _tamam || !mounted) return;
    setState(() => _soruyor = true);
    final oldu = await Biyo.sor();
    if (!mounted) return;
    setState(() { _soruyor = false; _tamam = oldu; });
    if (!oldu) return;
    titre();
    await Future<void>.delayed(const Duration(milliseconds: 520)); // tik çizilsin
    if (!mounted) return;
    await _cik.forward();
    oturum.kilidiAc();
  }
  @override
  Widget build(BuildContext context) {
    final b = oturum.ben!, pay = MediaQuery.paddingOf(context);
    return AnimatedBuilder(animation: _cik, builder: (_, cocuk) => Transform.translate(offset: Offset(0, -MediaQuery.sizeOf(context).height * 1.08 * egri.transform(_cik.value)), child: cocuk), child: Material(color: gece, child: CustomPaint(
      painter: _Zemin(), child: Padding(padding: EdgeInsets.fromLTRB(28, pay.top + 24, 28, pay.bottom + 20), child: Column(children: [
        const Spacer(flex: 3),
        Yuz.k(b, boy: 96), const SizedBox(height: 18),
        Text('${b['ad']}', textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: tip(25, w7, Colors.white, 1.2)),
        const Spacer(flex: 2),
        Dokun(basinca: _sor, etiket: c('Kilidi aç'), kucul: .94, child: Nabiz(acik: _soruyor, renk: acik, yay: 16, child: Container(
          width: 116, height: 116, alignment: Alignment.center,
          decoration: const Kabartma(ust: Color(0xFFFBFDFA), alt: Color(0xFFCFE3D2), isik: Colors.white, kenar: Color(0xE6FFFFFF), kalin: 2.5, golge: BoxShadow(color: Color(0x59000000), blurRadius: 26, offset: Offset(0, 12))),
          child: AnimatedSwitcher(duration: const Duration(milliseconds: 200), child: _tamam ? const TikCiz(boy: 52) : const Ikon('yuz', boy: 54, renk: koyuYesil)),
        ))),
        const SizedBox(height: 20),
        Text(c('Yüzünüzle açın'), textAlign: TextAlign.center, style: tip(16, w5, Colors.white)),
        const Spacer(flex: 3),
        Dokun(basinca: oturum.cik, child: Padding(padding: const EdgeInsets.all(14), child: Text(c('Şifreyle gir'), style: tip(16, w6, acik)))),
      ])),
    )));
  }
}

class _Zemin extends CustomPainter {
  _Zemin() : super(repaint: DalgaSaati.an);
  @override
  void paint(Canvas t, Size s) {
    for (final (i, z) in [yesil, orta, acik].indexed) {
      final y = s.height * (.80 + i * .07);
      final p = Path()..moveTo(0, s.height)..lineTo(0, y);
      final k = DalgaSaati.an.value * .8 + i * 1.7;
      for (var x = 0.0; x <= s.width + 8; x += 8) { p.lineTo(x, y + sin(x / s.width * 5 + k) * 13); }
      t.drawPath(p..lineTo(s.width, s.height)..close(), Paint()..color = z.withValues(alpha: .16));
    }
  }
  @override
  bool shouldRepaint(_Zemin o) => false;
}
