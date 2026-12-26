// by-code yuEZ
// Ana ekran: firma tarafı bekleyen işlerini, aday kendi sürecini, yönetici adayı tekliflerini görür.
import 'dart:math';
import 'package:flutter/material.dart';
import '../arac.dart';
import '../oturum.dart';
import '../parca/butun.dart';
import '../parca/kabartma.dart';
import '../parca/ikon.dart';
import '../parca/parca.dart';
import '../parca/alan.dart';
import '../parca/sayfa.dart';
import '../parca/surgu.dart';
import '../sunucu.dart';
import '../tema.dart';
import 'aday.dart';
import 'adaylar.dart';
import 'basvurular.dart';
import 'kabuk.dart';
import 'ortak.dart';

class Ana extends StatelessWidget {
  const Ana({super.key, required this.gir});
  final Animation<double> gir;
  // Girişten sonra parçalar sırayla yerine gelir
  Widget _gel(int sira, Widget w) => AnimatedBuilder(animation: gir, builder: (_, cocuk) {
        final t = egri.transform(((gir.value - .42 - sira * .07) / .4).clamp(0.0, 1.0));
        return t >= 1 ? cocuk! : Opacity(opacity: t, child: Transform.translate(offset: Offset(0, 60 * (1 - t)), child: cocuk));
      }, child: w);
  void _asama(String k) { adaySuzgeci.value = k; sekme.value = 'adaylar'; }

  @override
  Widget build(BuildContext context) => Veriyle(anahtar: 'genel', sol: benim(), sag: zil(), dipte: dipPayi, getir: () => sunucu.al('/genel'), ciz: (context, g, yenile) {
        final isler = (g['isler'] as List).cast<J>(), n = g['bekleyen'] as int, sayi = g['sayilar'] as J, bakanlik = (g['bakanlik'] as List).cast<J>(), ucus = (g['ucuslar'] as List).cast<J>();
        final kutular = <(String, int, String, VoidCallback)>[
          if (oturum.admin) ('basvurular', g['yeniBasvuru'], c('Başvuru'), () => git(const Basvurular())),
          for (final a in oturum.asamalar) if (!(oturum.rol == 'otel' && ['basvuru', 'mulakat'].contains(a[0])) && !(oturum.admin && a[0] == 'basvuru') && (sayi[a[0]] ?? 0) > 0 && a[0] != 'cikti') (asamaIkon[a[0]]!, sayi[a[0]], c(asamaKisa[a[0]]!), () => _asama(a[0])),
        ];
        return Sayfa(
          baslik: n == 0 ? c('Bugün bekleyen\n[[işiniz yok]]') : c('Bugün sizi\n[[{n} iş bekliyor]]', {'n': n}), baslikYeri: 6, sol: benim(), sag: zil(), dipte: dipPayi, yenile: yenile,
          icerik: [
            kutu(_gel(0, isler.isEmpty ? Kart(child: Row(children: [Container(width: 56, height: 56, alignment: Alignment.center, decoration: const Kabartma.nane(), child: const Ikon('tik', renk: koyuYesil)), const SizedBox(width: 16), Expanded(child: Text(c('Her şey yolunda. Yeni bir iş gelince burada görürsünüz.'), style: tip(15.5)))])) : IsYigini(isler, key: ValueKey(isler.map((a) => a['id']).join())))),
            if (kutular.isNotEmpty) kutu(_gel(1, AcilanSatirlar([for (final (i, (s, k, ad, f)) in kutular.indexed) SurguluKart(key: ValueKey(s), simge: s, ad: ad, sayi: k, ac: f, zemin: const [gece, acik, bej, soluk][i % 4], renk: i % 4 == 0 ? Colors.white : yazi)]))),
            if (n > 1) kutu(_gel(2, Bolum(c('Sırada'), sag: c('Hepsini gör'), basinca: () => _asama('isler')))),
            if (n > 1) SliverList.list(children: [for (final (i, a) in isler.skip(1).indexed) _gel(3 + min(i, 3), AdaySatiri(a, isle: true))]),
            if (bakanlik.isNotEmpty) kutu(Bolum(c('Bakanlık değerlendirmesi'))),
            if (bakanlik.isNotEmpty) kutu(SatirKarti([for (final a in bakanlik) Satir(yan: 16, bas: Halka(a['gecen'] ?? 0, oturum.sure, simge: 'banka'), baslik: a['ad'], alt: c('Başvuru: {t}', {'t': gun(a['bakanlik_tarih'])}), sag: Etiket(gunYazi(a['gecen'] ?? 0), enAz: 70, tur: (a['gecen'] ?? 0) >= oturum.sure ? 'sari' : ''), basinca: () => git(AdayEkrani(a['id'], a)))])),
            if (ucus.isNotEmpty) kutu(Bolum(c('Yaklaşan varışlar'))),
            if (ucus.isNotEmpty) kutu(SatirKarti([for (final a in ucus) Satir(yan: 16, bas: Container(width: 50, height: 50, alignment: Alignment.center, decoration: const Kabartma(ust: Color(0xFFFBF7EC), alt: Color(0xFFE6DCC3), isik: Colors.white, kenar: Color(0xB3FFFFFF), r: 17, kalin: 1.5, golge: BoxShadow(color: Color(0x1A2B3A30), blurRadius: 7, offset: Offset(0, 3))), child: Column(mainAxisSize: MainAxisSize.min, children: [Text(gunAy(a['varis']).split(' ').first, textScaler: TextScaler.noScaling, style: tip(18, w7, yazi, 1.1)), Text(gunAy(a['varis']).split(' ').last, textScaler: TextScaler.noScaling, style: tip(12, w6, yazi, 1.1))])), baslik: a['ad'], alt: '${a['ucus_no']}, ${saat(a['varis'])}', sag: const Ikon('ok', boy: 18, renk: koyuYesil), basinca: () => git(AdayEkrani(a['id'], a)))])),
          ],
        );
      });
}

// Bekleyen işler üst üste kart olarak durur. Kart yana atılınca sıradaki öne gelir.
class IsYigini extends StatefulWidget {
  const IsYigini(this.isler, {super.key});
  final List<J> isler;
  @override
  State<IsYigini> createState() => _IsYiginiState();
}

class _IsYiginiState extends State<IsYigini> with SingleTickerProviderStateMixin {
  late final _an = AnimationController.unbounded(vsync: this);
  int _ilk = 0;
  @override
  void dispose() { _an.dispose(); super.dispose(); }
  Future<void> _birak(DragEndDetails d) async {
    final w = MediaQuery.sizeOf(context).width, h = d.primaryVelocity ?? 0;
    if (_an.value.abs() > w * .28 || h.abs() > 700 && h.sign == _an.value.sign) {
      titre();
      await _an.animateTo(_an.value.sign * w * 1.25, duration: const Duration(milliseconds: 220), curve: Curves.easeOut);
      if (mounted) setState(() { _ilk = (_ilk + 1) % widget.isler.length; _an.value = 0; });
    } else { _an.animateWith(Yay(_an.value, 0, h)); }
  }
  Widget _kart(J a) => Container(
        padding: const EdgeInsets.all(20), decoration: Kabartma.kart(r: 32),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [Yuz.k(a, boy: 70), const SizedBox(width: 15), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(a['ad'], maxLines: 2, overflow: TextOverflow.ellipsis, style: tip(20, w7, yazi, 1.2)), const SizedBox(height: 3), Text(isYeri(a), maxLines: 2, overflow: TextOverflow.ellipsis, style: tip(15, FontWeight.w400, yaziAcik))]))]),
          const SizedBox(height: 18),
          Row(children: [Expanded(child: Kelimeli(oturum.etiket(a['asama']), satir: 2, stil: tip(16.5, w6, yazi, 1.25))), const SizedBox(width: 10), Etiket(kacGun(a['guncel']) <= 0 ? c('Bugün geldi') : c('{n} gündür bekliyor', {'n': kacGun(a['guncel'])}), tur: 'sari')]),
          const SizedBox(height: 18),
          SurguluSatir(simge: 'mesajlar', yazisi: c('Mesaj'), ac: () => dene(() => mesajYaz(a)), sol: Dugme(yapilacak(a), is_: () { git(AdayEkrani(a['id'], a)); }, simge: MediaQuery.sizeOf(context).width < 370 ? null : asamaIkon[a['asama']], boy: 58)),
        ]),
      );
  @override
  Widget build(BuildContext context) {
    final l = widget.isler, w = MediaQuery.sizeOf(context).width, arka = min(l.length - 1, 2);
    return Padding(padding: const EdgeInsets.fromLTRB(kenar, 0, kenar, 36), child: AnimatedBuilder(animation: _an, builder: (_, _) {
      final t = (_an.value.abs() / (w * .7)).clamp(0.0, 1.0);
      return Stack(clipBehavior: Clip.none, children: [
        for (var i = arka; i > 0; i--) Positioned(left: 20.0 * (i - t), right: 20.0 * (i - t), bottom: -10.0 * (i - t), top: 30, child: DecoratedBox(decoration: BoxDecoration(color: Color.lerp(const [acik, Color(0xFF7F9A85)][i - 1], i == 1 ? Colors.white : acik, t), borderRadius: BorderRadius.circular(32)))),
        if (l.length > 1 && t > 0) Positioned.fill(child: Opacity(opacity: t, child: _kart(l[(_ilk + 1) % l.length]))),
        GestureDetector(
          onHorizontalDragUpdate: l.length < 2 ? null : (d) => _an.value += d.primaryDelta!, onHorizontalDragEnd: l.length < 2 ? null : _birak,
          child: Transform.translate(offset: Offset(_an.value, _an.value.abs() * .05), child: Transform.rotate(angle: _an.value / w * .16, child: _kart(l[_ilk % l.length]))),
        ),
      ]);
    }));
  }
}

String _selam() => c('Merhaba {ad}', {'ad': '\n[[${'${oturum.ben!['ad']}'.split(' ').first}]]'});

const _hal = {'onay': 'Onayınız bekleniyor', 'sunuldu': 'İşletme inceliyor', 'gorusme': 'Görüşme', 'teklif': 'Teklif', 'basladi': 'İşe başladı', 'tamam': 'İşe başladı', 'olumsuz': 'Süreç bitti'};
class YoneticiAna extends StatelessWidget {
  const YoneticiAna({super.key});
  Future<void> _karar(int id, bool onay) async { await sunucu.gonder('/profil/surecler/$id', {'onay': onay}); haber(c('Kararınızı kaydettik')); yenileHepsi(); }
  @override
  Widget build(BuildContext context) => Veriyle(anahtar: 'tekliflerim', baslik: _selam(), alt: '\u00a0', sol: benim(), sag: zil(), dipte: dipPayi, getir: () async => await Future.wait([sunucu.al('/profil'), sunucu.al('/profil/surecler')]), ciz: (context, v, yenile) {
        final p = v[0] as J, liste = (v[1]['liste'] as List).cast<J>(), tam = p['tam'] == true, bekler = liste.any((s) => s['durum'] == 'onay'); // onay bekleyen iş varsa en üstte durur
        final kimlik = kutu(Kart(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [Yuz.k(oturum.ben!, boy: 62), const SizedBox(width: 15), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('${p['pozisyon']}'.isEmpty ? c('Pozisyonunuzu yazın') : c(p['pozisyon']), style: tip(18.5, w7)), if ('${p['sehir']}'.isNotEmpty || (p['deneyim'] ?? 0) > 0) Text([if ('${p['sehir']}'.isNotEmpty) p['sehir'], if ((p['deneyim'] ?? 0) > 0) c('{n} yıl', {'n': p['deneyim']})].join(', '), style: tip(14.5, FontWeight.w400, yaziAcik))]))]),
            const SizedBox(height: 16), Dugme(tam ? c('Özgeçmişimi düzenle') : c('CV\'nizi tamamlayın'), renk: tam ? buz : yesil, yaziRengi: tam ? koyuYesil : Colors.white, simge: 'kalem', is_: () { sekme.value = 'profil'; }),
          ])));
        return Sayfa(baslik: _selam(), alt: tam ? c('CV\'niz The PeopleOn ekibinde') : c('CV\'nizi tamamlayın'), sol: benim(), sag: zil(), dipte: dipPayi, yenile: yenile, icerik: [
          if (!bekler) kimlik,
          kutu(Bolum(c('Süreçlerim'))),
          if (liste.isEmpty) kutu(Bos(c('Henüz bir süreciniz yok. The PeopleOn ekibi CV\'nizi bir otele önerdiğinde burada görürsünüz.'), simge: 'arama')),
          for (final s in liste) kutu(Kart(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Butun(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: Text(c(s['pozisyon']), style: tip(18, w7))), const SizedBox(width: 10), Etiket(c(_hal[s['durum']] ?? ''), tur: s['durum'] == 'olumsuz' ? 'kotu' : s['durum'] == 'onay' ? 'sari' : '')]),
            Text('${s['otel'] ?? c('Adı gizli tutulan bir işletme')}, ${s['sehir']}', style: tip(14.5, FontWeight.w400, yaziAcik)),
            ])),
            if ('${s['aciklama'] ?? ''}'.isNotEmpty) Butun(child: Padding(padding: const EdgeInsets.only(top: 12), child: Text(s['aciklama'], style: tip(15)))),
            if (s['gorusme'] != null && ['gorusme', 'teklif'].contains(s['durum'])) Padding(padding: const EdgeInsets.only(top: 12), child: Text(c('Görüşme: {t}', {'t': gunSaat(s['gorusme'])}), style: tip(15, w6))),
            if (s['baslama'] != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text('${c('İşe başlama tarihi')}: ${gun(s['baslama'])}', style: tip(15, w6))),
            if (s['durum'] == 'onay') ...[
              Butun(child: Padding(padding: const EdgeInsets.symmetric(vertical: 14), child: Text(c('CV\'nizi bu işletmeye gönderelim mi? Telefonunuz ve e-postanız ayrıca paylaşılmaz.'), style: tip(15)))),
              Butun(child: Row(children: [Expanded(flex: 3, child: Dugme(c('Evet, gönderin'), boy: 52, is_: () => dene(() => _karar(s['id'], true)))), const SizedBox(width: 10), Expanded(flex: 2, child: Dugme(c('Hayır'), boy: 52, renk: bej, yaziRengi: yazi, is_: () => dene(() => _karar(s['id'], false))))])),
            ],
            if (['sunuldu', 'gorusme', 'teklif'].contains(s['durum'])) Padding(padding: const EdgeInsets.only(top: 14), child: Kucuk(c('Vazgeç, bilgilerimi geri çek'), tur: 'kotu', basinca: () => eminMi(c('Bu süreçten vazgeçiyor musunuz?'), c('İşletme bilgilerinizi artık göremez ve süreç biter.'), () => _karar(s['id'], false), c('Vazgeçiyorum')))),
          ]))),
          if (bekler) kimlik,
        ]);
      });
}
