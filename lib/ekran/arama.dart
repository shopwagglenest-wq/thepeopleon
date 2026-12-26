// by-code yuEZ
// Yönetici aramaları: otel ya da The PeopleOn açar, adaylar ayrıntı ekranında ilerler.
import 'package:flutter/material.dart';
import '../arac.dart';
import '../oturum.dart';
import '../parca/alan.dart';
import '../parca/ikon.dart';
import '../parca/parca.dart';
import '../parca/sayfa.dart';
import '../sunucu.dart';
import '../tema.dart';
import 'formlar.dart';
import 'havuz.dart';
import 'ortak.dart';
export 'formlar.dart' show aramaFormu;

const _durum = {'onay': 'Aday onayı bekleniyor', 'sunuldu': 'Otele sunuldu', 'gorusme': 'Görüşme', 'teklif': 'Teklif', 'basladi': 'İşe başladı', 'tamam': 'Takip tamamlandı', 'olumsuz': 'Süreç bitti'};

class Arama extends StatelessWidget {
  const Arama({super.key});
  @override
  Widget build(BuildContext context) => Veriyle(anahtar: 'arama', baslik: c('Yönetici Arama'), getir: () => sunucu.al('/arama'), ciz: (context, d, yenile) {
        final l = (d['liste'] as List).cast<J>();
        return Sayfa(baslik: c('Yönetici Arama'), yenile: yenile, sag: Yuvarlak('arti', etiket: c('Yeni arama'), zemin: gece, basinca: aramaFormu), icerik: [
          if (oturum.admin) kutu(Kart(basinca: () => git(const Havuz()), child: Row(children: [const Yuvarlak('arama', etiket: '', zemin: soluk, renk: koyuYesil), const SizedBox(width: 14), Expanded(child: Text(c('Yönetici havuzu'), style: tip(17, w6))), const Ikon('ok', boy: 16, renk: yaziAcik)]))),
          if (l.isEmpty) kutu(Bos(c('Henüz yönetici araması yok. Genel müdür, departman müdürü gibi pozisyonlar için buradan arama açabilirsiniz.'), simge: 'arama')),
          SliverList.list(children: [for (final a in l) Opacity(opacity: a['acik'] == true ? 1 : .6, child: Kart(basinca: () => git(AramaIci(a['id'], c(a['pozisyon']))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [Expanded(child: Text(c(a['pozisyon']), style: tip(18, w7))), if (a['acik'] != true || a['gizli'] == true) Etiket(a['acik'] == true ? c('Gizli') : c('Kapalı'), tur: 'bej')]), Text('${a['otel']}, ${a['sehir']}', style: tip(14.5, FontWeight.w400, yaziAcik)), const SizedBox(height: 16),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [for (final (ad, n) in [('Onay beklenen', a['hazirlik']), ('Otele sunulan', a['sunulan']), ('İşe başlayan', a['baslayan'])]) Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('$n', style: tip(24, w7)), Text(c(ad), style: tip(13, FontWeight.w400, yaziAcik))]))]),
          ])))]),
        ]);
      });
}

class AramaIci extends StatelessWidget {
  const AramaIci(this.id, this.baslik, {super.key});
  final int id;
  final String baslik;
  void _islem(J k, J x) {
    final alan = (x['alan'] as List).cast<J>();
    formAc(baslik: c(x['ad']), alt: k['ad'], kisi: Yuz.k(k, boy: 52), dugme: c(x['ad']), olumsuz: x['olumsuz'] == true, metin: alan.isNotEmpty ? null : x['kod'] == 'izin' ? c('{ad} adlı adaya yeni bir onay bağlantısı gönderilir, eskisi çalışmaz.', {'ad': k['ad']}) : c('{ad} için bu adımı onaylıyor musunuz?', {'ad': k['ad']}),
        alanlar: [for (final f in alan) Alan(f['ad'], c(f['etiket']), tur: f['tur'], deger: f['tur'] == 'gun' ? iso(DateTime.now()) : null)], gonder: (v) async { final r = await sunucu.gonder('/eslesme/${k['id']}/islem/${x['kod']}', v); yenileHepsi(); r['adres'] == null ? haber(c('İşlem kaydedildi.')) : onayBagi(r['adres']); });
  }
  @override
  Widget build(BuildContext context) => Veriyle(anahtar: 'arama$id', baslik: baslik, kose: 28, alt: '\u00a0', getir: () => sunucu.al('/arama/$id'), ciz: (context, d, yenile) {
        final a = d['arama'] as J, l = (d['adaylar'] as List).cast<J>(), admin = oturum.admin;
        return Sayfa(baslik: c(a['pozisyon']), alt: '${a['otel']}, ${a['sehir']}', kose: 28, yenile: yenile, sag: Yuvarlak('diger', etiket: c('Diğer işlemler'), zemin: gece, basinca: () => menuAc(c(a['pozisyon']), [if (admin && a['acik'] == true) ('arti', c('Havuzdan gönder'), () => git(const Havuz()), false), ('kapali', a['acik'] == true ? c('Aramayı kapat') : c('Yeniden aç'), () => dene(() async { await sunucu.gonder('/arama/$id/durum'); yenileHepsi(); }), false)])), icerik: [
          kutu(Padding(padding: const EdgeInsets.fromLTRB(kenar, 22, kenar, 0), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if ('${a['aciklama'] ?? ''}'.isNotEmpty) Text(a['aciklama'], style: tip(16, FontWeight.w400, yazi, 1.5)), if ('${a['dil'] ?? ''}'.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 10), child: Text('${c('İstenen diller')}: ${dilAdlari(a['dil'])}', style: tip(14.5, FontWeight.w400, yaziAcik))),
            if (a['gizli'] == true) Padding(padding: const EdgeInsets.only(top: 10), child: Text(c('Gizli arama. Adaylara otelin adı söylenmez.'), style: tip(14.5, FontWeight.w400, yaziAcik))),
          ]))),
          kutu(Bolum(c('Adaylar'))),
          if (!admin && (d['hazirlik'] ?? 0) > 0) kutu(Padding(padding: const EdgeInsets.fromLTRB(kenar, 0, kenar, 12), child: Text(c('{n} adayın onayı bekleniyor. Onay verince burada görünür.', {'n': d['hazirlik']}), style: tip(14.5, FontWeight.w400, yaziAcik)))),
          if (l.isEmpty) kutu(Bos(admin ? c('Henüz aday eklenmedi.') : c('Size sunulan aday henüz yok.'), simge: 'adaylar')),
          SliverList.list(children: [for (final k in l) Kart(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Dokun(basinca: () => git(Kisi(k['yadayi_id'], k['ad'], foto: k['foto'])), child: Row(children: [Yuz.k(k, boy: 56), const SizedBox(width: 14), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(k['ad'], style: tip(17.5, w7)), Text('${c('${k['pozisyon']}')}${'${k['sehir'] ?? ''}'.isEmpty ? '' : ', ${k['sehir']}'}, ${c('{n} yıl', {'n': k['deneyim']})}', style: tip(14, FontWeight.w400, yaziAcik))])), const Ikon('ok', boy: 16, renk: yaziAcik)])),
            Padding(padding: const EdgeInsets.only(top: 13), child: Etiket(c(_durum[k['durum']]!), tur: k['durum'] == 'olumsuz' ? 'kotu' : ['onay', 'gorusme', 'teklif'].contains(k['durum']) ? 'sari' : '')),
            if (k['durum'] == 'basladi') Padding(padding: const EdgeInsets.only(top: 14), child: Row(children: [Halka(((k['gecen'] ?? 0) as int).clamp(0, 999), d['sure']), const SizedBox(width: 14), Expanded(child: Text(c('{t} tarihinde başladı. {n} günlük uyum takibi sürüyor.', {'t': gun(k['baslama']), 'n': d['sure']}), style: tip(14.5)))])),
            if (k['gorusme'] != null && ['gorusme', 'teklif'].contains(k['durum'])) Padding(padding: const EdgeInsets.only(top: 12), child: Text(c('Görüşme: {t}', {'t': gunSaat(k['gorusme'])}), style: tip(15, w6))),
            if (k['neden'] != null && k['durum'] == 'olumsuz') Padding(padding: const EdgeInsets.only(top: 12), child: Uyari(c(k['neden']))),
            if ('${k['rapor'] ?? ''}'.isNotEmpty) Container(width: double.infinity, margin: const EdgeInsets.only(top: 14), padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: kum, borderRadius: BorderRadius.circular(18)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(c('The PeopleOn notu'), style: tip(13.5, w6, yesil)), const SizedBox(height: 4), Text(k['rapor'], style: tip(15))])),
            for (final t in (k['takip'] as List? ?? [])) Padding(padding: const EdgeInsets.only(top: 12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(t['metin'], style: tip(15, w5)), Text('${t['ad'] ?? ''}, ${gunSaat(t['tarih'])}', style: tip(13, FontWeight.w400, yaziAcik))])),
            if (admin && k['onay_tarih'] != null && k['durum'] != 'olumsuz') Padding(padding: const EdgeInsets.only(top: 12), child: Text(c('Aday bilgilerinin paylaşılmasını {t} tarihinde onayladı.', {'t': gunSaat(k['onay_tarih'])}), style: tip(13.5, FontWeight.w400, yaziAcik))),
            Padding(padding: const EdgeInsets.only(top: 15), child: Wrap(spacing: 8, runSpacing: 8, children: [for (final x in (k['islemler'] as List).cast<J>()) Kucuk(c(x['ad']), tur: x['olumsuz'] == true ? 'kotu' : 'iyi', basinca: () => _islem(k, x)), if (admin && k['telefon'] != null) Kucuk(c('Ara'), simge: 'telefon', basinca: () => ara(k['telefon'])), if (admin && k['eposta'] != null) Kucuk(c('E-posta'), simge: 'posta', basinca: () => postaYaz(k['eposta']))])),
          ]))]),
        ]);
      });
}
