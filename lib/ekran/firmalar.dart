// by-code yuEZ
import 'package:flutter/material.dart';
import '../arac.dart';
import '../parca/alan.dart';
import '../parca/butun.dart';
import '../parca/kabartma.dart';
import '../parca/parca.dart';
import '../parca/sayfa.dart';
import '../sunucu.dart';
import '../tema.dart';
import 'formlar.dart';
import 'ortak.dart';
export 'formlar.dart' show yeniFirma;

class Firmalar extends StatefulWidget {
  const Firmalar({super.key});
  @override
  State<Firmalar> createState() => _FirmalarState();
}

class _FirmalarState extends State<Firmalar> {
  String _tur = 'otel';
  void _menu(J f) => menuAc(f['ad'], kisi: Yuz(f['ad'], boy: 52, simge: 'firmalar'), [
        if ('${f['telefon'] ?? ''}'.isNotEmpty) ('telefon', c('Ara'), () => ara(f['telefon']), false),
        if (f['eposta'] != null) ('posta', c('E-posta yaz'), () => postaYaz(f['eposta']), false),
        if (f['kisi_id'] != null) ...[
          ('kalem', c('Düzenle'), () => firmaDuzenle(f), false),
          ('baglanti', f['hesap'] == true ? c('Şifre bağlantısı') : c('Davet bağlantısı al'), () => dene(() async => linkGoster((await sunucu.gonder('/hesap/${f['kisi_id']}/davet'))['adres'])), false),
          ('kapali', f['aktif'] == true ? c('Hesabı kapat') : c('Hesabı aç'), () { Future<void> d() async { await sunucu.gonder('/hesap/${f['kisi_id']}/durum'); yenileHepsi(); } f['aktif'] == true ? eminMi(c('Hesabı kapat'), c('{ad} panele giremez. Adayları ve kayıtları silinmez, hesabı istediğiniz zaman yeniden açabilirsiniz.', {'ad': f['ad']}), d) : dene(d); }, f['aktif'] == true),
        ],
      ]);
  bool _isVar(J f) => '${f['telefon'] ?? ''}'.isNotEmpty || f['eposta'] != null || f['kisi_id'] != null; // yapılacak iş yoksa menü açılmaz
  // Sayısı koyu yazılan küçük kutu
  Widget _sayi(String metin, int n) => Expanded(child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11), decoration: BoxDecoration(color: buz, borderRadius: BorderRadius.circular(16)),
        child: Text.rich(TextSpan(children: [for (final (i, p) in metin.split('{n}').indexed) ...[if (i > 0) TextSpan(text: '$n', style: tip(18, w7)), TextSpan(text: p)]]), style: tip(14)),
      ));
  Widget _kart(J f, int acik) => Butun(child: Padding(padding: const EdgeInsets.fromLTRB(kenar, 0, kenar, 12), child: Kaydir(
        key: ValueKey(f['id']), eylemler: [if ('${f['telefon'] ?? ''}'.isNotEmpty) ('telefon', c('Ara'), orta, () => ara(f['telefon'])), if (f['kisi_id'] != null) ('kalem', c('Düzenle'), yesil, () => firmaDuzenle(f))],
        child: YuksekKart(ic: const EdgeInsets.all(14), basinca: _isVar(f) ? () => _menu(f) : null, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            HarfKutusu(f['ad']), const SizedBox(width: 13),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(f['ad'], maxLines: 2, overflow: TextOverflow.ellipsis, style: tip(17, w6)), Text('${f['sehir']}, ${ulke(f['ulke'])}', style: tip(14, FontWeight.w400, yaziAcik))])),
            if (f['kisi_id'] != null && f['aktif'] != true) Etiket(c('Kapalı'), tur: 'kotu'), if (_isVar(f)) Yuvarlak('diger', etiket: c('Diğer işlemler'), zemin: Colors.transparent, renk: yaziAcik, boy: 40, basinca: () => _menu(f)),
          ]),
          const SizedBox(height: 12), Row(children: [_sayi(c('{n} aday'), f['aday']), if (f['tur'] == 'otel') ...[const SizedBox(width: 9), _sayi(c('{n} açık talep'), acik)]]),
          const SizedBox(height: 11), BilgiSatiri([('kisi', f['kisi'] ?? c('Hesabı yok')), if ('${f['telefon'] ?? ''}'.isNotEmpty) ('telefon', f['telefon'])]),
        ])),
      )));
  @override
  Widget build(BuildContext context) => Veriyle(anahtar: 'firmalar', baslik: c('Firmalar'), getir: () async {
        final r = await Future.wait([sunucu.al('/firmalar'), sunucu.al('/talepler')]), acik = <String, int>{};
        for (final t in r[1]['liste']) { if (t['acik'] == true) acik[t['otel']] = (acik[t['otel']] ?? 0) + 1; }
        return {...r[0], 'acik': acik};
      }, ciz: (context, d, yenile) {
        final l = [for (final f in (d['liste'] as List).cast<J>()) if (f['tur'] == _tur) f];
        return Sayfa(baslik: c('Firmalar'), yenile: yenile, sag: Yuvarlak('arti', etiket: c('Yeni firma'), zemin: gece, basinca: yeniFirma), icerik: [
          kutu(Bolmeli(secenek: {'otel': c('Oteller'), 'acenta': c('Acentalar')}, secili: _tur, sec: (k) => setState(() => _tur = k))), const SliverToBoxAdapter(child: SizedBox(height: 14)),
          if (l.isEmpty) kutu(Bos(c('Henüz firma yok.'), simge: 'firmalar')),
          SliverList.list(children: [for (final f in l) _kart(f, d['acik'][f['ad']] ?? 0)]),
        ]);
      });
}
