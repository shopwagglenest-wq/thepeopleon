// by-code yuEZ
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'arac.dart';
import 'ekran/giris.dart';
import 'ekran/kabuk.dart';
import 'ekran/kilit.dart';
import 'oturum.dart';
import 'parca/dalga.dart';
import 'parca/parca.dart';
import 'tema.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  runApp(const Uygulama());
}

class Uygulama extends StatelessWidget {
  const Uygulama({super.key, this.acilis = true});
  final bool acilis;
  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: oturum, builder: (_, _) => MaterialApp(
        title: 'PeopleOn', debugShowCheckedModeBanner: false, theme: tema(), navigatorKey: gezgin,
        locale: Locale(dil), supportedLocales: [for (final d in diller.keys) Locale(d)], localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) => MediaQuery.withClampedTextScaling(maxScaleFactor: 1.3, child: DalgaSaati(child: Stack(fit: StackFit.expand, children: [child!, if (oturum.kilitli && oturum.ben != null) const KilitEkrani()]))),
        home: Kok(acilis: acilis),
      ));
}

// Giriş yapılmışsa ekranları, yapılmamışsa giriş ekranını gösterir. Arada koyu alan ekranı kaplar, sonra yukarı çekilir.
class Kok extends StatefulWidget {
  const Kok({super.key, this.acilis = true});
  final bool acilis;
  @override
  State<Kok> createState() => _KokState();
}

class _KokState extends State<Kok> with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final _perde = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  bool _icerde = false;
  late bool _acilis = widget.acilis;
  @override
  void initState() { super.initState(); _icerde = !widget.acilis && oturum.ben != null; if (_icerde) _perde.value = 1; oturum.addListener(_bak); WidgetsBinding.instance.addObserver(this); }
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) => oturum.gorunum(state);
  @override
  void dispose() { WidgetsBinding.instance.removeObserver(this); oturum.removeListener(_bak); _perde.dispose(); super.dispose(); }
  void _bak() {
    if (_icerde && oturum.ben == null) {
      gezgin.currentState?.popUntil((r) => r.isFirst);
      setState(() { _icerde = false; _acilis = false; });
    }
  }
  void _gir() { setState(() => _icerde = true); _perde.forward(from: 0); oturum.acildi(); }
  @override
  Widget build(BuildContext context) => Stack(fit: StackFit.expand, children: [
        if (_icerde) Kabuk(key: ValueKey('${oturum.ben?['id']}$dil'), gir: _perde) else GirisEkrani(acilis: _acilis, tamam: _gir),
        if (_icerde) IgnorePointer(child: CustomPaint(painter: _Perde(_perde))),
      ]);
}

class _Perde extends CustomPainter {
  _Perde(this.an) : super(repaint: an);
  final Animation<double> an;
  @override
  void paint(Canvas t, Size s) {
    if (an.value >= .8) return;
    final k = egri.transform((an.value / .72).clamp(0.0, 1.0)), sol = 1 - ((an.value - .55) / .25).clamp(0.0, 1.0);
    t.drawPath(koyuAlan(s, s.height + 40 - (s.height - 222) * k, DalgaSaati.an.value, dalga: 16), Paint()..color = gece.withValues(alpha: sol));
  }
  @override
  bool shouldRepaint(_Perde o) => false;
}
