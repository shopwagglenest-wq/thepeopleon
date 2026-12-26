// by-code yuEZ
// Adayın yolculuğu: kalan gün, uçuş kartı, karşılama, otel ve ilk iş günü.
import 'package:flutter/material.dart';
import '../arac.dart';
import '../oturum.dart';
import '../parca/butun.dart';
import '../parca/ikon.dart';
import '../parca/kabartma.dart';
import '../parca/parca.dart';
import '../parca/sayfa.dart';
import '../sunucu.dart';
import '../tema.dart';
import 'kabuk.dart';
import 'surecim.dart';

// Antalya'ya, İzmir'e: Türkçede şehir adına gelen ek
String yere(String ad) {
  if (dil != 'tr') return ad;
  final s = ad.toLowerCase(), son = s.split('').lastWhere('aeıioöuü'.contains, orElse: () => 'a'), kalin = 'aıou'.contains(son);
  return "$ad'${'aeıioöuü'.contains(s[s.length - 1]) ? 'y' : ''}${kalin ? 'a' : 'e'}";
}

class Yolculuk extends StatelessWidget {
  const Yolculuk({super.key});
  @override
  Widget build(BuildContext context) => Veriyle(anahtar: 'yolculuk', alt: '\u00a0', sol: benim(), sag: zil(), dipte: dipPayi, getir: () => sunucu.al('/adaylar/${oturum.ben!['aday_id']}'), ciz: (context, d, yenile) {
        final a = d['aday'] as J, varis = tarih(a['varis']), var_ = a['ucus_no'] != null && varis != null, yer = '${a['nereye'] ?? c('Türkiye')}', kalan = var_ ? -kacGun(a['varis']) : 0;
        final adim = <(String, String, String)>[
          ('servis', c('Karşılama ve lojman'), '${a['lojman'] ?? c('Otel bilgiyi ekleyince burada görürsünüz.')}'),
          if (a['otel'] != null) ('ev', c('Çalışacağınız otel'), '${a['otel']}'),
          ('canta', c('İlk iş günü'), a['isbasi'] == null ? c('Varışınızdan sonra belli olur.') : uzunGun(tarih(a['isbasi'])!)),
        ];
        return Sayfa(
          baslik: !var_ ? c('Yolculuğunuz\n[[hazırlanıyor]]') : kalan > 0 ? c('{yer}\n[[{n} gün]]', {'yer': yere(yer), 'n': kalan}) : kalan == 0 ? c('Bugün\n[[yoldasınız]]') : c('{yer}\n[[hoş geldiniz]]', {'yer': yere(yer)}),
          alt: !var_ ? c('Uçuşunuz belli olunca burada görürsünüz.') : a['lojman'] == null ? c('Uçuşunuz hazır.') : c('Uçuşunuz ve adresiniz hazır.'),
          sol: benim(), sag: zil(), dipte: dipPayi, yenile: yenile,
          icerik: [
            if (var_) kutu(_UcusKarti(a, yer)) else kutu(Bos(c('Çalışma izniniz çıkınca acentanız uçuşunuzu ekler.'), simge: 'ucak')),
            if (var_) kutu(Padding(padding: const EdgeInsets.only(top: 12), child: Kart(ic: const EdgeInsets.fromLTRB(16, 16, 16, 0), child: Column(children: [for (final (i, (s, b, m)) in adim.indexed) Butun(child: IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Column(children: [Simge(s), if (i < adim.length - 1) Expanded(child: Container(width: 3, constraints: const BoxConstraints(minHeight: 20), decoration: BoxDecoration(color: acik, borderRadius: BorderRadius.circular(2))))]), const SizedBox(width: 14),
              Expanded(child: Padding(padding: const EdgeInsets.only(top: 1, bottom: 18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(b, style: tip(16.5, w6)), Text(m, style: tip(14.5, FontWeight.w400, yaziAcik))]))),
            ])))])))),
          ],
        );
      });
}

class _UcusKarti extends StatelessWidget {
  const _UcusKarti(this.a, this.yer);
  final J a;
  final String yer;
  @override
  Widget build(BuildContext context) {
    final kalkti = tarih(a['kalkis']);
    Widget uc(String ad, String s, bool sag) => Expanded(child: Column(crossAxisAlignment: sag ? CrossAxisAlignment.end : CrossAxisAlignment.start, children: [FittedBox(fit: BoxFit.scaleDown, child: Text(ad, style: tip(20.5, w7, Colors.white))), Text(s, style: tip(14.5, FontWeight.w400, const Color(0xFFE3EAE4)))]));
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: kenar), padding: const EdgeInsets.fromLTRB(21, 12, 21, 13), decoration: Kabartma.kart(renk: yesil),
      child: Column(children: [
        SizedBox(height: 82, child: TweenAnimationBuilder<double>(tween: Tween(begin: 0, end: 1), duration: const Duration(milliseconds: 1200), curve: Curves.easeInOutCubic, builder: (_, t, _) => CustomPaint(size: const Size(double.infinity, 82), painter: _Yay(t), child: Align(alignment: Alignment(-1 + t, -1), child: Opacity(opacity: (t * 2).clamp(0, 1), child: Container(width: 48, height: 48, alignment: Alignment.center, decoration: const Kabartma.nane(), child: Transform.rotate(angle: .55 + .25 * t, child: const Ikon('ucak', boy: 25, renk: koyuYesil)))))))),
        const SizedBox(height: 8),
        Row(children: [uc('${a['nereden'] ?? ulke('${a['ulke']}')}', kalkti == null ? '' : saat(kalkti), false), const SizedBox(width: 14), uc(yer, saat(a['varis']), true)]),
        const SizedBox(height: 14),
        Row(children: [Expanded(child: Text(uzunGun(tarih(a['varis'])!), style: tip(14, w6, Colors.white))), Text('${a['ucus_no']}', style: tip(14, w6, Colors.white))]),
      ]),
    );
  }
}

class _Yay extends CustomPainter {
  _Yay(this.k);
  final double k;
  @override
  void paint(Canvas t, Size s) {
    final p = Path()..moveTo(17, s.height - 6)..quadraticBezierTo(s.width / 2, -28, s.width - 17, s.height - 6), m = p.computeMetrics().first, r = Paint()..color = acik;
    for (var x = 9.0; x < m.length * k - 6; x += 9) { t.drawCircle(m.getTangentForOffset(x)!.position, 1.4, r); }
    for (final x in [17.0, s.width - 17]) { t.drawCircle(Offset(x, s.height - 6), 5.5, Paint()..color = bej); }
  }
  @override
  bool shouldRepaint(_Yay o) => o.k != k;
}
