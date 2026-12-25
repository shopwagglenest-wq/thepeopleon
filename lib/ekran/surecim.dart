// by-code yuEZ
// Adayın iki ekranı: dalgalı yolda süreci ve belgeleri.
import 'dart:math';
import 'package:flutter/material.dart';
import '../arac.dart';
import '../oturum.dart';
import '../parca/alan.dart';
import '../parca/ikon.dart';
import '../parca/kabartma.dart';
import '../parca/parca.dart';
import '../parca/sayfa.dart';
import '../sunucu.dart';
import '../tema.dart';
import 'kabuk.dart';
import 'kamera.dart';
import 'ortak.dart';
import 'sohbet.dart';

const _baslik = {
  'basvuru': 'Başvurunuz\n[[alındı]]', 'mulakat': 'Sıra\n[[mülakatta]]', 'otel': 'Profiliniz\n[[otelde]]', 'evrak': 'Belgeleriniz\n[[toplanıyor]]', 'vize': 'Dosyanız\n[[vizede]]', 'bakanlik': 'Dosyanız\n[[bakanlıkta]]',
  'izin': 'İzniniz\n[[onaylandı]]', 'ret': 'Başvurunuz\n[[reddedildi]]', 'ucus': 'Türkiye\n[[sizi bekliyor]]', 'cikti': 'Süreciniz\n[[sona erdi]]',
};
const _soz = {
  'basvuru': 'Başvurunuz alındı. Acentanız sizinle görüşecek.', 'mulakat': 'Mülakat aşamasındasınız.', 'otel': 'Otel profilinizi inceliyor.', 'evrak': 'Otel sizi onayladı. Belgeleriniz toplanıyor.', 'vize': 'Belgeleriniz tamam. Vize başvurunuz hazırlanıyor.',
  'bakanlik': 'Çalışma izniniz değerlendiriliyor.', 'izin': 'Çalışma izniniz onaylandı. Uçuşunuz planlanıyor.', 'ret': 'Çalışma izni başvurunuz reddedildi.', 'ucus': 'Uçuşunuz hazır. Türkiye sizi bekliyor.', 'cikti': 'Süreciniz sonlandırıldı.',
};
// Yolda dar yer olduğundan adımların kısa adı
const _kisa = {'basvuru': 'Başvuru', 'mulakat': 'Mülakat', 'otel': 'Otel Onayı', 'evrak': 'Evrak', 'vize': 'Vize', 'bakanlik': 'Bakanlık', 'izin': 'İzin', 'ret': 'Ret', 'ucus': 'Uçuş', 'cikti': 'Ayrıldı'};

String belgeSimge(J b) => const {'pasaport': 'pasaport', 'kimlik': 'pasaport', 'diploma': 'diploma', 'adli': 'adli', 'saglik': 'saglik', 'ek_sertifika': 'muhur', 'ek_dil': 'dil'}[b['tur']] ?? 'dosya';
Future<dynamic> _al() => sunucu.al('/adaylar/${oturum.ben!['aday_id']}');
bool _bitti(J a) => a['isbasi'] != null || a['asama'] == 'cikti';
// Adaydan beklenenler: önce geri çevrilenler, sonra hiç yüklenmeyenler
List<J> _beklenen(J d) {
  if (_bitti(d['aday'])) return const [];
  final l = (d['belgeler'] as List).cast<J>();
  return [...l.where((b) => b['durum'] == 'ret'), ...l.where((b) => b['durum'] == null)];
}
Future<void> belgeCek(J b) async {
  final d = await git<Dosya>(Kamera(belgeAdi(b)));
  if (d != null) await _yolla(b, d);
}
Future<void> _yolla(J b, Dosya d) => dene(() async { await sunucu.yukle('/adaylar/${oturum.ben!['aday_id']}/belge/${b['tur']}', d); yenileHepsi(); }, 'Belge yüklendi');

class Surecim extends StatelessWidget {
  const Surecim({super.key});
  @override
  Widget build(BuildContext context) => Veriyle(anahtar: 'surecim', baslik: c('Sürecim'), getir: () async => await Future.wait([_al(), sunucu.al('/mesajlar')]), ciz: (context, v, yenile) {
        final d = v[0] as J, a = d['aday'] as J, bekler = _beklenen(d), sohbet = (v[1]['liste'] as List).cast<J>().firstOrNull, kanallar = d['kanallar'] as List, l = adimlar(a), yer = l.lastIndexWhere((s) => s.$3 == 'simdi');
        return Sayfa(
          baslik: a['isbasi'] != null ? c('İşe\n[[başladınız]]') : c(_baslik[a['asama']]!), alt: a['isbasi'] != null ? c('Süreciniz tamamlandı.') : a['asama'] == 'cikti' || a['asama'] == 'ret' ? c(_soz[a['asama']]!) : c('{n}. adımdasınız, toplam {m} adım var.', {'n': yer + 1, 'm': l.length}),
          sol: benim(), sag: zil(), dipte: dipPayi, yenile: yenile,
          icerik: [
            kutu(SurecYolu(l)),
            if (a['ret_nedeni'] != null) kutu(Padding(padding: const EdgeInsets.symmetric(horizontal: kenar), child: Uyari(a['ret_nedeni']))),
            if (bekler.isNotEmpty) kutu(_Beklenen(bekler)) else kutu(_Bilgi(a)),
            if (sohbet != null) kutu(Satir(bas: const Simge('mesajlar'), baslik: '${sohbet['metin']}', alt: '${zaman(sohbet['tarih'])}, ${karsi(sohbet)}', kalin: sohbet['yeni'] == true, basinca: () => git(Sohbet(sohbet['id'], baslik: karsi(sohbet), alt: ''))))
            else if (kanallar.isNotEmpty) kutu(Satir(bas: const Simge('mesajlar'), baslik: c('Sorunuz mu var?'), alt: karsi({...a, 'kanal': 'personel'}), basinca: () => dene(() => mesajYaz(a, kanallar)))),
            kutu(Bolum(c('Bilgiler'))),
            kutu(Bilgiler([(c('Otel'), a['otel']), (c('Pozisyon'), c(a['pozisyon'])), (c('Acenta'), a['acenta']), (c('Referans kodu'), a['ref_kodu']), (c('İşe başlama tarihi'), gun(a['isbasi']))], yuksek: true)),
          ],
        );
      });
}

class Simge extends StatelessWidget {
  const Simge(this.ad, {super.key, this.boy = 46});
  final String ad;
  final double boy;
  @override
  Widget build(BuildContext context) => Container(width: boy, height: boy, alignment: Alignment.center, decoration: const Kabartma.simge(), child: Ikon(ad, boy: boy * .5, cift: true));
}

// Yeşil kart: adaydan beklenen belge
class _Beklenen extends StatelessWidget {
  const _Beklenen(this.l);
  final List<J> l;
  @override
  Widget build(BuildContext context) {
    final b = l.first, ret = b['durum'] == 'ret';
    return _YesilKart(basinca: () => sekme.value = 'belgeler', ust: c('Sizden beklenen'), simge: belgeSimge(b), baslik: belgeAdi(b), alt: ret ? '${b['neden'] ?? c('Reddedildi')}' : c('Bu belge henüz yüklenmedi.'), child: Column(children: [
      Dugme(ret ? c('Tekrar çek') : c('Şimdi çek'), simge: 'kamera', renk: Colors.white, yaziRengi: yazi, boy: 51, is_: () { belgeCek(b); }),
      if (l.length > 1) Dokun(basinca: () => sekme.value = 'belgeler', child: Padding(padding: const EdgeInsets.fromLTRB(12, 14, 12, 0), child: Text(c('{n} belge daha bekliyor', {'n': l.length - 1}), style: tip(14.5, w6, soluk)))),
    ]));
  }
}

class _Bilgi extends StatelessWidget {
  const _Bilgi(this.a);
  final J a;
  @override
  Widget build(BuildContext context) => _YesilKart(basinca: a['asama'] == 'ucus' ? () => sekme.value = 'yolculuk' : null, ust: c('Şu an'), simge: a['isbasi'] != null ? 'onay' : asamaIkon[a['asama']]!, baslik: a['isbasi'] != null ? c('Başarılar dileriz') : c('Sizden beklenen bir şey yok'),
      alt: a['isbasi'] != null ? '${a['otel']}' : a['asama'] == 'bakanlik' ? c('Başvurudan bu yana {n} gün geçti', {'n': a['gecen'] ?? 0}) : c(_soz[a['asama']]!));
}

class _YesilKart extends StatelessWidget {
  const _YesilKart({required this.ust, required this.simge, required this.baslik, required this.alt, this.child, this.basinca});
  final String ust, simge, baslik, alt;
  final VoidCallback? basinca;
  final Widget? child;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(kenar, 4, kenar, 12),
        child: YuksekKart(renk: yesil, ic: const EdgeInsets.all(19), basinca: basinca, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(ust, style: tip(14.5, w6, soluk)), const SizedBox(height: 11),
          Row(children: [
            Container(width: 53, height: 53, alignment: Alignment.center, decoration: const BoxDecoration(color: kum, shape: BoxShape.circle), child: Ikon(simge, boy: 28, cift: true)), const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Kelimeli(baslik, stil: tip(18, w7, Colors.white, 1.25)), const SizedBox(height: 2), Text(alt, style: tip(14.5, FontWeight.w400, const Color(0xFFE3EAE4)))])),
          ]),
          if (child != null) ...[const SizedBox(height: 17), child!],
        ])),
      );
}

// Dalgalı yol: geçilen adımlar yeşil şerit, sıradaki büyük yuvarlak, kalanlar soluk. Açılışta yol bulunulan adıma kadar uzar.
class SurecYolu extends StatefulWidget {
  const SurecYolu(this.l, {super.key});
  final List<(String, String, String)> l;
  @override
  State<SurecYolu> createState() => _YolState();
}

class _YolState extends State<SurecYolu> with SingleTickerProviderStateMixin {
  static const _ara = 79.0, _ilk = 41.0, _ust = 54.0, _alt = 98.0;
  late final _an = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..forward();
  ScrollController? _kay;
  int get _yer { final i = widget.l.indexWhere((s) => s.$3 == 'simdi'); return i < 0 ? widget.l.length - 1 : i; }
  @override
  void didUpdateWidget(SurecYolu o) { super.didUpdateWidget(o); if (o.l.where((s) => s.$3 == 'bitti').length != widget.l.where((s) => s.$3 == 'bitti').length) _an.forward(from: 0); }
  @override
  void dispose() { _an.dispose(); _kay?.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    final l = widget.l, n = l.length, w = max(MediaQuery.sizeOf(context).width, _ilk * 2 + _ara * (n - 1)), g = MediaQuery.sizeOf(context).width;
    final nokta = [for (var i = 0; i < n; i++) Offset(_ilk + i * _ara, i.isEven ? _ust : _alt)];
    _kay ??= ScrollController(initialScrollOffset: (nokta[_yer].dx - g * .68).clamp(0, w - g));
    return Semantics(label: '${c('Süreç')}: ${l[_yer].$2}', child: SizedBox(height: 172, child: SingleChildScrollView(controller: _kay, scrollDirection: Axis.horizontal, physics: const BouncingScrollPhysics(), child: SizedBox(width: w, child: AnimatedBuilder(animation: _an, builder: (_, _) {
      final yol = Curves.easeInOutCubic.transform((_an.value * 1.25).clamp(0, 1)) * (_yer + 1);
      return Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(child: CustomPaint(painter: _YolBoya(nokta, min(yol - .5, _yer.toDouble()), l[_yer].$3 == 'bitti'))),
        for (final (i, (kod, _, hal)) in l.indexed) () {
          final kotu = ['ret', 'cikti'].contains(kod), simdi = hal == 'simdi', boy = simdi ? 60.0 : hal == 'bitti' ? 37.0 : 41.0, t = hal.isEmpty ? 1.0 : Curves.easeOutBack.transform(((yol - i) * 1.6).clamp(0.0, 1.0));
          return Positioned(left: nokta[i].dx - 50, top: nokta[i].dy - boy / 2, width: 100, child: Column(children: [
            Transform.scale(scale: t, child: Container(
              width: boy, height: boy, alignment: Alignment.center,
              decoration: BoxDecoration(shape: BoxShape.circle, color: hal == 'bitti' ? yesil : Colors.white, border: Border.all(color: simdi ? (kotu ? kirmizi : altin) : hal == 'bitti' ? kum : Colors.white, width: simdi ? 4 : 2.5), boxShadow: simdi ? golge : const [BoxShadow(color: Color(0x12212A25), blurRadius: 8, offset: Offset(0, 3))]),
              child: hal == 'bitti' ? const Ikon('tik', boy: 16, renk: Colors.white) : Ikon(asamaIkon[kod]!, boy: simdi ? 28 : 19, renk: simdi ? (kotu ? kirmizi : yazi) : const Color(0xFF7D877F), cift: simdi && !kotu),
            )),
            const SizedBox(height: 7),
            Text(c(_kisa[kod]!), maxLines: 1, overflow: TextOverflow.visible, softWrap: false, textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.1), style: tip(13, simdi ? w7 : w6, hal.isEmpty ? const Color(0xFF66716A) : yazi)),
          ]));
        }(),
      ]);
    })))));
  }
}

class _YolBoya extends CustomPainter {
  _YolBoya(this.n, this.dolu, this.hepsi);
  final List<Offset> n;
  final double dolu; // kaçıncı adıma kadar yeşil
  final bool hepsi;
  @override
  void paint(Canvas t, Size s) {
    final l = [Offset(n.first.dx - 79, n.first.dy + 10), ...n], p = Path()..moveTo(l.first.dx, l.first.dy);
    for (var i = 1; i < l.length; i++) { final a = l[i - 1], b = l[i], o = (b.dx - a.dx) * .5; p.cubicTo(a.dx + o, a.dy, b.dx - o, b.dy, b.dx, b.dy); }
    final ol = p.computeMetrics().first, kes = l.first.dx + 79 + dolu * 79;
    void serit(Path y, double k, Color r) => t.drawPath(y, Paint()..style = PaintingStyle.stroke..strokeWidth = k..color = r..strokeJoin = StrokeJoin.round);
    serit(p, 26, const Color(0xFFE6DFCF));
    // Yeşil kısım x'e göre kesilir
    t..save()..clipRect(Rect.fromLTRB(-10, 0, kes, s.height));
    final y = ol.extractPath(0, ol.length);
    serit(y, 27, const Color(0xFF566E5C)); serit(y, 18, orta); serit(y, 9, acik);
    t.restore();
  }
  @override
  bool shouldRepaint(_YolBoya o) => o.dolu != dolu || o.n.length != n.length;
}

class Belgelerim extends StatelessWidget {
  const Belgelerim({super.key});
  // 3'ü tamam: sayının okunuşuna göre ek
  static String _ekli(int n) => dil != 'tr' ? '$n' : '$n\'${n % 10 == 0 ? const {0: 'ı', 10: 'u', 20: 'si', 30: 'u'}[n] ?? 'ı' : const ['', 'i', 'si', 'ü', 'ü', 'i', 'sı', 'si', 'i', 'u'][n % 10]}';
  static Widget _tik([double boy = 21]) => Container(width: boy, height: boy, alignment: Alignment.center, decoration: const BoxDecoration(color: yesil, shape: BoxShape.circle), child: Ikon('tik', boy: boy * .58, renk: Colors.white));
  static void _ac(J b) => belgeAc('/belge/${b['id']}/dosya');
  static void _menu(J b) => menuAc(belgeAdi(b), [('goz', c('Aç'), () => _ac(b), false), ('kamera', c('Tekrar çek'), () => belgeCek(b), false)]);

  @override
  Widget build(BuildContext context) => Veriyle(anahtar: 'belgelerim', baslik: c('Belgeler'), getir: _al, ciz: (context, d, yenile) {
        final l = (d['belgeler'] as List).cast<J>(), ekler = ((d['ekler'] ?? []) as List).cast<J>(), kapali = _bitti(d['aday']), pay = MediaQuery.paddingOf(context).bottom;
        List<J> hal(String? h) => l.where((b) => b['durum'] == h).toList();
        final tamam = hal('onay'), bakilan = hal('bekliyor'), ret = hal('ret'), yok = hal(null), bekler = ret.length + yok.length, bitti = l.isNotEmpty && tamam.length == l.length;
        return Stack(children: [
          Sayfa(
            baslik: l.isEmpty ? '[[${c('Belgeler')}]]' : c('{n} belgeden\n[[{m} tamam]]', {'n': l.length, 'm': _ekli(tamam.length)}),
            alt: l.isEmpty ? null : bitti ? c('Eksik belgeniz yok.') : [if (bakilan.isNotEmpty) c('{n} inceleniyor', {'n': bakilan.length}), if (bekler > 0) c('{n} sizi bekliyor', {'n': bekler})].join(', '),
            yan: l.isEmpty ? null : _Halka(tamam.length, bekler, l.length), sol: benim(), sag: zil(), dipte: dipPayi + (ekler.isEmpty || kapali ? 0 : 64), yenile: yenile,
            icerik: [
              if (l.isEmpty) kutu(Bos(c('Sizden belge istendiğinde burada görürsünüz.'), simge: 'belgeler')),
              if (bitti) kutu(Container(
                margin: const EdgeInsets.fromLTRB(kenar, 0, kenar, 14), padding: const EdgeInsets.all(14), decoration: Kabartma.renk(yesil, r: 26),
                child: Row(children: [Container(width: 44, height: 44, alignment: Alignment.center, decoration: const BoxDecoration(color: Color(0x38FFFFFF), shape: BoxShape.circle), child: const Ikon('tik', boy: 23, renk: Colors.white)), const SizedBox(width: 14),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(c('Belgeleriniz hazır'), style: tip(16.5, w7, Colors.white)), Text(c('Şu an yapmanız gereken bir şey yok'), style: tip(14, FontWeight.w400, const Color(0xFFE3EAE4)))]))]),
              )),
              for (final b in ret) kutu(Container(
                margin: const EdgeInsets.fromLTRB(kenar, 0, kenar, 12), padding: const EdgeInsets.all(17), decoration: const Kabartma(ust: Colors.white, alt: Color(0xFFF8FAF6), isik: altin, kenar: altin, r: 28, kalin: 1.8),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Row(children: [Container(width: 46, height: 46, alignment: Alignment.center, decoration: const BoxDecoration(color: sari, shape: BoxShape.circle), child: Ikon(belgeSimge(b), boy: 24, cift: true)), const SizedBox(width: 13),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Kelimeli(belgeAdi(b), stil: tip(16.5, w7)), Text('${b['neden'] ?? c('Reddedildi')}', style: tip(14, w5, sariKoyu))]))]),
                  if (!kapali) ...[const SizedBox(height: 14), Dugme(c('Tekrar çek'), simge: 'kamera', boy: 46, is_: () { belgeCek(b); })],
                ]),
              )),
              if (yok.isNotEmpty) kutu(Kart(ic: const EdgeInsets.fromLTRB(16, 14, 16, 8), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                _bas(c('Bekleyenler'), yok.length),
                for (final b in yok) Padding(padding: const EdgeInsets.symmetric(vertical: 7), child: Row(children: [Simge(belgeSimge(b), boy: 42), const SizedBox(width: 13), Expanded(child: Kelimeli(belgeAdi(b), stil: tip(16, w6))), if (!kapali) Kucuk(c('Çek'), simge: 'kamera', basinca: () => belgeCek(b))])),
              ]))),
              for (final b in bakilan) kutu(Kart(ic: const EdgeInsets.fromLTRB(16, 13, 16, 13), basinca: kapali ? () => _ac(b) : () => _menu(b), child: Row(children: [Simge(belgeSimge(b), boy: 44), const SizedBox(width: 13), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Kelimeli(belgeAdi(b), stil: tip(16, w6)), Text(kacGun(b['tarih']) == 0 ? c('İnceleniyor, bugün gönderdiniz') : c('İnceleniyor, {t} gönderdiniz', {'t': gunAy(b['tarih'])}), style: tip(14, FontWeight.w400, yaziAcik)), const SizedBox(height: 7), const _Akis(),
              ]))]))),
              if (bitti) kutu(Kart(ic: const EdgeInsets.symmetric(horizontal: 14, vertical: 4), child: Column(children: [for (final (i, b) in tamam.indexed) Dokun(basinca: () => _ac(b), kucul: .985, child: Container(
                padding: const EdgeInsets.symmetric(vertical: 7), decoration: BoxDecoration(border: i == 0 ? null : const Border(top: BorderSide(color: Color(0x1F3A5542)))),
                child: Row(children: [Simge(belgeSimge(b), boy: 38), const SizedBox(width: 13), Expanded(child: Kelimeli(belgeAdi(b), stil: tip(16, w6))), _tik(), const SizedBox(width: 11), const Ikon('ok', boy: 17, renk: yaziAcik)]),
              ))])))
              else if (tamam.isNotEmpty) kutu(Kart(ic: const EdgeInsets.fromLTRB(13, 13, 13, 13), child: LayoutBuilder(builder: (context, k) {
                final en = k.maxWidth < 300 ? k.maxWidth : (k.maxWidth - 8) / 2;
                return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: _bas(c('Onaylananlar'), tamam.length)), const SizedBox(height: 5),
                  Wrap(spacing: 8, runSpacing: 8, children: [for (final b in tamam) SizedBox(width: en, child: Dokun(basinca: () => _ac(b), child: Container(
                    height: 50, padding: const EdgeInsets.symmetric(horizontal: 8), decoration: BoxDecoration(color: const Color(0xD9FFFFFF), borderRadius: BorderRadius.circular(18)),
                    child: Row(children: [Container(width: 34, height: 34, alignment: Alignment.center, decoration: const BoxDecoration(color: buz, shape: BoxShape.circle), child: Ikon(belgeSimge(b), boy: 18, cift: true)), const SizedBox(width: 8), Expanded(child: Text(belgeAdi(b), maxLines: 2, overflow: TextOverflow.ellipsis, style: tip(14, w6, yazi, 1.15))), const SizedBox(width: 5), _tik(19)]),
                  )))]),
                ]);
              }))),
            ],
          ),
          if (ekler.isNotEmpty && !kapali) Positioned(right: kenar, bottom: (pay > 0 ? pay : 8) + 84, child: Material(type: MaterialType.transparency, child: Dokun(basinca: () => belgeEkle(ekler), etiket: c('Belge ekle'), child: Container(
            height: 45, padding: const EdgeInsets.symmetric(horizontal: 17), decoration: Kabartma.renk(yesil), child: Row(mainAxisSize: MainAxisSize.min, children: [const Ikon('arti', boy: 20, renk: Colors.white), const SizedBox(width: 9), Text(c('Belge ekle'), style: tip(15, w7, Colors.white))]),
          )))),
        ]);
      });
  static Widget _bas(String ad, int n) => Padding(padding: const EdgeInsets.only(bottom: 4), child: Row(children: [Expanded(child: Text(ad, style: tip(14.5, w6, yaziAcik))), Text('$n', style: tip(14.5, w7, yaziAcik))]));
}

// Belge halkası: her belge bir dilim. Yeşil onaylı, sarı adaydan beklenen, soluk incelenen.
class _Halka extends StatelessWidget {
  const _Halka(this.tamam, this.bekler, this.hepsi);
  final int tamam, bekler, hepsi;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(tween: Tween(begin: 0, end: 1), duration: const Duration(milliseconds: 900), curve: Curves.easeOutCubic, builder: (_, t, w) => CustomPaint(size: const Size.square(70), painter: _HalkaBoya(tamam, bekler, hepsi, t), child: w),
      child: SizedBox(width: 70, height: 70, child: Center(child: tamam == hepsi ? const Ikon('tik', boy: 30, renk: acik) : Text('$tamam/$hepsi', textScaler: TextScaler.noScaling, style: tip(18, w7, Colors.white)))));
}

class _HalkaBoya extends CustomPainter {
  _HalkaBoya(this.tamam, this.bekler, this.hepsi, this.t);
  final int tamam, bekler, hepsi;
  final double t;
  @override
  void paint(Canvas k, Size s) {
    final dilim = 2 * pi / hepsi, ara = hepsi == 1 ? 0.0 : .24;
    for (var i = 0; i < hepsi; i++) {
      final g = ((t * hepsi) - i).clamp(0.0, 1.0);
      if (g > 0) k.drawArc((Offset.zero & s).deflate(4), -pi / 2 + i * dilim + ara / 2, max(.01, dilim - ara) * g, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 6.5..strokeCap = StrokeCap.round..color = i < tamam ? acik : i < tamam + bekler ? altin : const Color(0xFF4B574F));
    }
  }
  @override
  bool shouldRepaint(_HalkaBoya o) => o.t != t || o.tamam != tamam || o.bekler != bekler || o.hepsi != hepsi;
}

// İnceleme sürüyor: ince çizgide gidip gelen yeşil
class _Akis extends StatefulWidget {
  const _Akis();
  @override
  State<_Akis> createState() => _AkisState();
}

class _AkisState extends State<_Akis> with SingleTickerProviderStateMixin {
  late final _an = AnimationController(vsync: this, duration: const Duration(milliseconds: 1900));
  @override
  void didChangeDependencies() { super.didChangeDependencies(); if (MediaQuery.disableAnimationsOf(context)) { _an..stop()..value = .5; } else if (!_an.isAnimating) { _an.repeat(reverse: true); } }
  @override
  void dispose() { _an.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Container(height: 4, decoration: BoxDecoration(color: soluk, borderRadius: BorderRadius.circular(2)), child: AnimatedBuilder(animation: _an, builder: (_, _) => Align(alignment: Alignment(Curves.easeInOut.transform(_an.value) * 2 - 1, 0), child: const FractionallySizedBox(widthFactor: .42, heightFactor: 1, child: DecoratedBox(decoration: BoxDecoration(color: yesil, borderRadius: BorderRadius.all(Radius.circular(2))))))));
}

// Adayın kendi isteğiyle eklediği belge: önce türü, sonra nereden alınacağı
Future<void> belgeEkle(List<J> ekler) async {
  var tur = ekler.first;
  final yol = await pencere<String>((b) => StatefulBuilder(builder: (b, ciz) => SingleChildScrollView(padding: EdgeInsets.fromLTRB(kenar, 0, kenar, MediaQuery.paddingOf(b).bottom + 18), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(padding: const EdgeInsets.only(top: 14, bottom: 14), child: Text(c('Belge ekle'), style: tip(23, w7))),
        Text(c('Hangi belge?'), style: tip(14.5, w6, yaziAcik)), const SizedBox(height: 9),
        Wrap(spacing: 8, runSpacing: 8, children: [for (final e in ekler) Dokun(basinca: () { titre(); ciz(() => tur = e); }, secili: e == tur, child: AnimatedContainer(
          duration: const Duration(milliseconds: 200), padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10), decoration: e == tur ? Kabartma.renk(yesil, golgeli: false) : const Kabartma.beyaz(golge: null), child: Text(belgeAdi(e), style: tip(14.5, w6, e == tur ? Colors.white : yazi)),
        ))]),
        const SizedBox(height: 18),
        for (final (s, ad, alt, k) in [('kamera', 'Kamerayla çek', 'Fotoğrafını şimdi çekin', 'kamera'), ('resim', 'Galeriden seç', 'Fotoğrafı zaten varsa', 'galeri'), ('dosya', 'Dosyalardan seç', 'PDF, Word veya resim', 'dosya')])
          Kart(dis: const EdgeInsets.only(bottom: 10), ic: const EdgeInsets.symmetric(horizontal: 13, vertical: 10), basinca: () => Navigator.pop(b, k), child: Row(children: [Simge(s, boy: 42), const SizedBox(width: 13), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(c(ad), style: tip(16, w6)), Text(c(alt), style: tip(14, FontWeight.w400, yaziAcik))])), const Ikon('ok', boy: 18, renk: yaziAcik)])),
      ]))));
  if (yol == null) return;
  if (yol == 'kamera') { await belgeCek(tur); return; }
  final d = await dosyaSec(galeri: yol == 'galeri');
  if (d != null) await _yolla(tur, d);
}
