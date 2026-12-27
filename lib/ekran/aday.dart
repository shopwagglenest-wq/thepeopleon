// by-code yuEZ
// Adayın ekranı: üstte yüzü ve kısayollar, altta süreci, belgeleri, bilgileri ve geçmişi.
import 'dart:math';
import 'package:flutter/material.dart';
import '../arac.dart';
import '../oturum.dart';
import '../parca/butun.dart';
import '../parca/kabartma.dart';
import '../parca/alan.dart';
import '../parca/hareket.dart';
import '../parca/ikon.dart';
import '../parca/parca.dart';
import '../parca/sayfa.dart';
import '../sunucu.dart';
import '../tema.dart';
import 'formlar.dart';
import 'foto.dart';
import 'kamera.dart';
import 'ortak.dart';

const belgeDurum = {'bekliyor': 'Bekliyor', 'onay': 'Onaylandı', 'ret': 'Reddedildi'};

class AdayEkrani extends StatelessWidget {
  AdayEkrani(this.id, this.on, {super.key});
  final int id;
  final J on; // listeden gelen bilgi, ayrıntı yüklenene kadar görünür
  final _belgeler = GlobalKey();

  Future<void> _islem(J x, J d) async {
    final a = d['aday'] as J, alan = (x['alan'] as List).cast<J>();
    await formAc(
      baslik: c(x['ad']), alt: a['ad'], kisi: Yuz.k(a, boy: 52), dugme: c(x['ad']), olumsuz: x['olumsuz'] == true, metin: alan.isEmpty ? c('{ad} için bu adımı onaylıyor musunuz?', {'ad': a['ad']}) : null,
      alanlar: [for (final f in alan) Alan(f['ad'], c(f['etiket']), gerekli: f['bos'] != true, tur: f['tur'] == 'talep' ? 'secim' : f['tur'], deger: f['tur'] == 'gun' ? iso(DateTime.now()) : null, secenek: f['tur'] == 'talep' ? {for (final t in d['talepler']) '${t['id']}': '${t['otel']}: ${c(t['pozisyon'])} (${t['adet']})'} : null)],
      gonder: (v) async { await sunucu.gonder('/adaylar/$id/islem/${x['kod']}', v); haber(c('İşlem kaydedildi.')); yenileHepsi(); },
    );
  }

  @override
  Widget build(BuildContext context) => Veriyle(anahtar: 'aday$id', baslik: on['ad'], kose: 30, alt: on['pozisyon'] == null || on['ulke'] == null ? '\u00a0' : isYeri(on), yuz: BuyukYuz(Yuz.k(on, boy: 90)), getir: () => sunucu.al('/adaylar/$id'), ciz: (context, d, yenile) {
        final a = d['aday'] as J, sorumlu = ['admin', 'acenta'].contains(oturum.rol), islemler = (d['islemler'] as List).cast<J>(), isler = islemler.where((x) => x['olumsuz'] != true).toList(), belgeler = (d['belgeler'] as List).cast<J>(), gecmis = (d['gecmis'] as List).cast<J>(), kanallar = d['kanallar'] as List;
        final otelTel = '${a['otel_tel'] ?? ''}', tel = '${a['telefon'] ?? ''}', gecince = !['basvuru', 'mulakat', 'otel'].contains(a['asama']);
        final ret = islemler.where((x) => ['reddet', 'ret'].any('${x['kod']}'.contains)).firstOrNull; // kararı veren kişi iki seçeneği de yan yana görür
        final onay = isler.isEmpty ? null : Dugme(c(isler.first['ad']), simge: asamaIkon[a['asama']], is_: () { _islem(isler.first, d); });
        final Widget? dip = onay != null ? ret == null ? onay : Row(children: [Expanded(flex: 3, child: onay), const SizedBox(width: 10), Expanded(flex: 2, child: Dugme(c('Reddet'), renk: pembe, yaziRengi: kirmizi, is_: () { _islem(ret, d); }))])
            : oturum.admin && a['asama'] == 'otel' && otelTel.isNotEmpty ? Dugme(c('Oteli ara'), simge: 'telefon', is_: () => ara(otelTel)) : null;
        final kisayol = <(String, String, VoidCallback)>[
          if (tel.isNotEmpty) ('telefon', c('Ara'), () => ara(tel)),
          if (kanallar.isNotEmpty) ('mesajlar', c('Mesaj'), () => dene(() => mesajYaz(a, kanallar))),
          ('dosya', c('Belgeler'), () { final b = _belgeler.currentContext; if (b != null) Scrollable.ensureVisible(b, duration: const Duration(milliseconds: 520), curve: egri, alignment: .2); }),
          if (sorumlu) ('kalem', c('Not'), () => formAc(baslik: c('Not ekle'), alt: a['ad'], kisi: Yuz.k(a, boy: 52), dugme: c('Kaydet'), alanlar: [Alan('metin', c('Notunuz'), tur: 'metin'), Alan('_', c('Notu yalnız The PeopleOn ve adayın acentası görür.'), tur: 'not')], gonder: (v) async { await sunucu.gonder('/adaylar/$id/not', {'metin': v['metin']}); haber(c('Not eklendi')); yenileHepsi(); })),
        ];
        final menu = <(String, String, VoidCallback, bool)>[
          for (final x in isler.skip(1)) ('ok', c(x['ad']), () => _islem(x, d), false),
          if (d['duzenle'] == true) ('kalem', c('Bilgileri düzenle'), () => adayDuzenle(a), false),
          if ('${a['eposta'] ?? ''}'.isNotEmpty) ('posta', c('E-posta yaz'), () => postaYaz(a['eposta']), false),
          if (oturum.admin && otelTel.isNotEmpty) ('telefon', c('Oteli ara'), () => ara(otelTel), false),
          if (oturum.admin && '${a['acenta_tel'] ?? ''}'.isNotEmpty) ('telefon', c('Acentayı ara'), () => ara(a['acenta_tel']), false),
          if (sorumlu && gecince && (d['hesap'] != 'acik' || oturum.admin)) ('baglanti', c('Davet bağlantısı al'), () => dene(() async => linkGoster((await sunucu.gonder('/adaylar/$id/davet'))['adres'])), false),
          for (final x in islemler.where((x) => x['olumsuz'] == true && (x != ret || onay == null))) ('ret', c(x['ad']), () => _islem(x, d), true),
          if (d['sil'] == true) ('cop', c('Adayı sil'), () => adaySil(a, () => gezgin.currentState!.pop()), true),
        ];
        return Sayfa(
          baslik: a['ad'], ortada: true, baslikYeri: 77, baslikBoy: 25, alt: isYeri(a), ustBoy: 118, kose: 30, dipte: dip == null ? 40 : 110, yenile: yenile, dip: dip,
          sag: menu.isEmpty ? null : Yuvarlak('diger', etiket: c('Diğer işlemler'), zemin: gece, basinca: () => menuAc(a['ad'], menu, kisi: Yuz.k(a, boy: 52))),
          yuz: BuyukYuz(Yuz.k(a, boy: 90), basinca: sorumlu ? () => fotoDegistir(Yuz.k(a, boy: 52), yol: '/adaylar/${a['id']}/foto', var_: a['foto'] != null, bitti: (_) => yenileHepsi()) : null),
          ust: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(top: 14, child: Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [for (final (s, ad, f) in kisayol) Flexible(child: SizedBox(width: 86, child: Column(children: [Yuvarlak(s, etiket: ad, boy: 56, basinca: f), const SizedBox(height: 7), ExcludeSemantics(child: Text(ad, maxLines: 1, overflow: TextOverflow.ellipsis, style: tip(13.5, w6, Colors.white)))])))])),
          ]),
          icerik: [
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
            if (a['ret_nedeni'] != null) kutu(Padding(padding: const EdgeInsets.symmetric(horizontal: kenar), child: Uyari(a['ret_nedeni']))),
            kutu(Padding(padding: const EdgeInsets.symmetric(horizontal: kenar + 2), child: SurecAdimlari(a))),
            if (islemler.isEmpty) kutu(Padding(padding: const EdgeInsets.fromLTRB(kenar + 2, 14, kenar, 0), child: Text(a['isbasi'] != null ? c('Süreç tamamlandı, aday işe başladı.') : a['asama'] == 'evrak' ? c('Tüm belgeler onaylanınca aday kendiliğinden vize adımına geçer.') : c('Şu anda sizden beklenen bir işlem yok.'), style: tip(14.5, FontWeight.w400, yaziAcik)))),
            kutu(Bolum(c('Belgeler'), key: _belgeler)),
            kutu(Kart(ic: const EdgeInsets.symmetric(vertical: 8), child: Column(children: [for (final b in belgeler) BelgeSatiri(b, aday: a), if (belgeler.isEmpty) Padding(padding: const EdgeInsets.all(18), child: Text(c('Belge yok'), style: tip(15, FontWeight.w400, yaziAcik)))]))),
            kutu(Bolum(c('Bilgiler'), sag: d['duzenle'] == true ? c('Düzenle') : null, basinca: () => adayDuzenle(a))),
            kutu(Bilgiler([
              (c('Acenta'), a['acenta']), (c('Otel'), a['otel']), (c('Referans kodu'), a['ref_kodu']), (c('Uçuş'), a['ucus_no'] == null ? null : '${a['ucus_no']}, ${gunSaat(a['varis'])}'), if (a['nereden'] != null || a['nereye'] != null) (c('Güzergâh'), [a['nereden'], a['nereye']].nonNulls.join(' - ')), (c('Karşılama ve lojman'), a['lojman']), (c('İşe başlama tarihi'), gun(a['isbasi'])),
              (c('Deneyim'), c('{n} yıl', {'n': a['deneyim']})), (c('Konuştuğu diller'), '${a['dil'] ?? ''}'.isEmpty ? null : dilAdlari(a['dil'])), (c('Doğum tarihi'), gun(a['dogum'])), if (sorumlu) (c('E-posta'), a['eposta']), if (sorumlu) (c('Telefon'), tel),
              if (sorumlu && gecince) (c('Hesap'), d['hesap'] == 'acik' ? c('Aday hesabını açtı.') : c('Aday henüz hesabını açmadı.')),
            ])),
            if (gecmis.isNotEmpty) kutu(Bolum(c('Geçmiş'))),
            if (gecmis.isNotEmpty) kutu(Gecmis([for (final k in gecmis) (c(k['olay']), detay(k['detay']), '${k['ad'] ?? c('Silinen hesap')}, ${gunSaat(k['tarih'])}')])),
          ],
        );
      });
}

String detay(String? s) { if (s == null || s.isEmpty) return ''; final p = s.split(': '); return [c(p.first), ...p.skip(1)].join(': '); }

// Adımlar yukarıdan aşağı iner. Önce yakındakiler görünür, dokununca hepsi açılır.
class SurecAdimlari extends StatefulWidget {
  const SurecAdimlari(this.a, {super.key});
  final J a;
  @override
  State<SurecAdimlari> createState() => _SurecState();
}

class _SurecState extends State<SurecAdimlari> with SingleTickerProviderStateMixin {
  // Yeşil çizgi yukarıdan aşağı dolar, ulaştığı adım yerine oturur. Adım değişince yalnız son parça dolar.
  late final _an = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..forward();
  @override
  void didUpdateWidget(SurecAdimlari o) { super.didUpdateWidget(o); if (o.a['asama'] != widget.a['asama']) _an.forward(from: .45); }
  @override
  void dispose() { _an.dispose(); super.dispose(); }
  bool _hepsi = false;
  String? _alt(String kod, String hal) {
    final a = widget.a, n = kacGun(a['guncel']);
    if (hal == 'bitti') return c('Tamamlandı');
    if (hal != 'simdi') return null;
    if (kod == 'otel') return n > 0 ? c('{n} gündür otelden cevap bekleniyor', {'n': n}) : c('Otelden cevap bekleniyor');
    if (kod == 'bakanlik') return c('Başvurudan bu yana {n} gün geçti', {'n': a['gecen'] ?? 0});
    return n > 0 ? c('{n} gündür bu adımda', {'n': n}) : c('Bugün bu adıma geçti');
  }
  @override
  Widget build(BuildContext context) {
    final l = adimlar(widget.a), son = l.lastIndexWhere((s) => s.$3.isNotEmpty), n = l.length;
    var bas = (son - 2).clamp(0, n), bit = (bas + 5).clamp(0, n);
    bas = (bit - 5).clamp(0, n);
    if (_hepsi) { bas = 0; bit = n; }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Expanded(child: Semantics(header: true, child: Text(c('Süreç'), style: tip(21, w7)))), Text(c('{n}. adım / {m}', {'n': son + 1, 'm': n}), style: tip(14.5, w6, yesil))]),
      const SizedBox(height: 16),
      AnimatedSize(duration: const Duration(milliseconds: 380), curve: egri, alignment: Alignment.topCenter, child: Column(children: [for (var i = bas; i < bit; i++) Butun(child: _adim(l[i], i == bit - 1, i < son, i - bas, max(1, son - bas + 1)))])),
      if (n > 5) Butun(child: Dokun(basinca: () => setState(() => _hepsi = !_hepsi), child: Padding(padding: const EdgeInsets.fromLTRB(46, 13, 24, 13), child: Text(_hepsi ? c('Daha az göster') : c('Bütün adımlar'), style: tip(14.5, w6, yesil))))),
    ]);
  }
  Widget _adim((String, String, String) s, bool sonuncu, bool dolu, int sira, int kac) {
    double t(double k) => ((_an.value * (kac + .4) - sira - k) * 1.8).clamp(0.0, 1.0);
    final (kod, ad, hal) = s;
    final kotu = ['ret', 'cikti'].contains(kod), alt = _alt(kod, hal);
    return IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Column(children: [
        AnimatedBuilder(animation: _an, builder: (_, w) => Transform.scale(scale: hal.isEmpty ? 1 : .55 + .45 * Curves.easeOutBack.transform(t(0)), child: w), child: Nabiz(acik: hal == 'simdi' && !kotu, renk: altin, child: AnimatedContainer(
            duration: const Duration(milliseconds: 420), curve: egri, width: 32, height: 32, alignment: Alignment.center, decoration: Kabartma.adim(hal, kotu: kotu),
            child: hal == 'bitti' ? const Ikon('tik', boy: 16, renk: Colors.white) : hal == 'simdi' ? Container(width: 10, height: 10, decoration: BoxDecoration(color: kotu ? kirmizi : const Color(0xFFB87A12), shape: BoxShape.circle)) : null))),
        if (!sonuncu) Expanded(child: Container(width: 3, constraints: const BoxConstraints(minHeight: 26), margin: const EdgeInsets.symmetric(vertical: 5), decoration: BoxDecoration(color: orta, borderRadius: BorderRadius.circular(2)),
            child: !dolu ? null : AnimatedBuilder(animation: _an, builder: (_, w) => Transform.scale(scaleY: t(.45), alignment: Alignment.topCenter, child: w), child: const DecoratedBox(decoration: BoxDecoration(color: yesil, borderRadius: BorderRadius.all(Radius.circular(2))), child: SizedBox.expand())))),
      ]),
      const SizedBox(width: 15),
      Expanded(child: Padding(padding: EdgeInsets.only(top: alt == null ? 5 : 1, bottom: sonuncu ? 4 : 14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(ad, style: tip(16.5, hal.isEmpty ? w5 : w6, hal.isEmpty ? yaziAcik : yazi)), if (alt != null) Text(alt, style: tip(14, FontWeight.w400, hal == 'simdi' ? (kotu ? kirmizi : sariKoyu) : yaziAcik))]))),
    ]));
  }
}

class BelgeSatiri extends StatelessWidget {
  const BelgeSatiri(this.b, {super.key, this.aday});
  final J b;
  final J? aday;
  Future<void> _yukle() async {
    final d = await belgeSor(belgeAdi(b));
    if (d != null) await dene(() async { await sunucu.yukle('/adaylar/${aday!['id']}/belge/${b['tur']}', d); yenileHepsi(); }, 'Belge yüklendi');
  }
  @override
  Widget build(BuildContext context) {
    final durum = b['durum'] as String?, admin = oturum.admin, yukler = aday != null && ['admin', 'acenta'].contains(oturum.rol) && durum != 'onay' && !(admin && durum == 'bekliyor');
    final (z, r, s) = switch (durum) { 'onay' => (const Kabartma.cam(), koyuYesil, 'tik'), 'ret' => (const Kabartma.pembe(), kirmizi, 'kapat'), 'bekliyor' => (const Kabartma.uyari(), sariKoyu, 'bekle'), _ => (const Kabartma.sonuk(), yaziAcik, belgeSimge(b)) };
    return Butun(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9), child: Column(children: [
      Row(children: [
        Container(width: 42, height: 42, alignment: Alignment.center, decoration: z, child: durum == 'onay' ? const TikCiz(boy: 22) : Ikon(s, boy: 22, renk: r)), const SizedBox(width: 13),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Kelimeli(belgeAdi(b), stil: tip(16, w6)), Text('${durum == null ? c('Yüklenmedi') : c(belgeDurum[durum]!)}${b['neden'] == null ? '' : ': ${b['neden']}'}', style: tip(13.5, FontWeight.w400, durum == 'ret' ? kirmizi : yaziAcik))])),
        if (b['id'] != null) Kucuk(c('Aç'), basinca: () => belgeAc('/belge/${b['id']}/dosya')) else if (yukler) MediaQuery.sizeOf(context).width < 370 ? Yuvarlak('yukle', etiket: c('Yükle'), zemin: buz, renk: koyuYesil, boy: 44, basinca: _yukle) : Kucuk(c('Yükle'), basinca: _yukle),
      ]),
      if (b['id'] != null && yukler) Padding(padding: const EdgeInsets.only(top: 10), child: SizedBox(width: double.infinity, child: Kucuk(c('Tekrar yükle'), simge: 'yukle', basinca: _yukle))),
      if (admin && aday != null && durum == 'bekliyor') Padding(padding: const EdgeInsets.only(top: 10), child: Row(children: [
        Expanded(child: Kucuk(c('Onayla'), tur: 'iyi', basinca: () => dene(() async { await sunucu.gonder('/belge/${b['id']}/karar', {'karar': 'onay'}); yenileHepsi(); }, 'Belge onaylandı'))), const SizedBox(width: 10),
        Expanded(child: Kucuk(c('Reddet'), tur: 'kotu', basinca: () => formAc(baslik: c('Belgeyi reddet'), alt: belgeAdi(b), dugme: c('Belgeyi reddet'), olumsuz: true, alanlar: [Alan('neden', c('Ret nedeni'), tur: 'metin')], gonder: (v) async { await sunucu.gonder('/belge/${b['id']}/karar', {'karar': 'ret', ...v}); haber(c('Belge reddedildi')); yenileHepsi(); }))),
      ])),
    ])));
  }
}
