// by-code yuEZ
// Sitenin rehber yazıları ve metinleri. SEO editörü de bu ekranları kullanır.
import 'package:flutter/material.dart';
import '../arac.dart';
import '../oturum.dart';
import '../parca/butun.dart';
import '../parca/alan.dart';
import '../parca/ikon.dart';
import '../parca/parca.dart';
import '../parca/sayfa.dart';
import '../sunucu.dart';
import '../tema.dart';
import 'adaylar.dart';
import 'formlar.dart';
import 'kabuk.dart';
import 'ortak.dart';

const _kapak = {'ekip': 'Otel ekibi', 'personel': 'Otel girişi', 'yonetici': 'Yöneticiler', 'indonesia': 'Endonezya', 'uzbekistan': 'Özbekistan', 'kyrgyzstan': 'Kırgızistan', 'kazakhstan': 'Kazakistan', 'turkmenistan': 'Türkmenistan', 'africa': 'Afrika', 'germany': 'Almanya', 'netherlands': 'Hollanda'};
bool get _kok => oturum.rol == 'seo';

class Yazilar extends StatelessWidget {
  const Yazilar({super.key});
  @override
  Widget build(BuildContext context) => Veriyle(anahtar: 'yazilar', baslik: _kok ? '[[${c('Rehber yazıları')}]]' : c('Rehber yazıları'), kose: 28, sol: _kok ? benim() : null, getir: () => sunucu.al('/seo/yazilar'), ciz: (context, d, yenile) {
        final l = (d['liste'] as List).cast<J>(), kapak = (d['kapaklar'] as List).cast<String>();
        return Sayfa(baslik: _kok ? '[[${c('Rehber yazıları')}]]' : c('Rehber yazıları'), kose: 28, sol: _kok ? benim() : null, dipte: _kok ? dipPayi : 40, yenile: yenile, sag: Yuvarlak('arti', etiket: c('Yeni yazı'), zemin: gece, basinca: () => git(Yazi(null, kapak))), icerik: [
          const SliverToBoxAdapter(child: SizedBox(height: 16)), if (l.isEmpty) kutu(Bos(c('Henüz yazı yok. İlk yazıyı yayınlayınca sitede Rehber sayfası açılır.'), simge: 'dosya')),
          SliverList.list(children: [for (final y in l) Satir(bas: const Yuvarlak('dosya', etiket: '', zemin: soluk, renk: koyuYesil, boy: 50), baslik: y['baslik'], alt: '${diller[y['dil']]}, ${gunSaat(y['guncel'])}', sag: Etiket(y['yayinda'] == true ? c('Yayında') : c('Taslak'), tur: y['yayinda'] == true ? '' : 'sari'), basinca: () => git(Yazi(y['id'], kapak)))]),
        ]);
      });
}

class Yazi extends StatelessWidget {
  const Yazi(this.id, this.kapaklar, {super.key});
  final int? id;
  final List<String> kapaklar;
  @override
  Widget build(BuildContext context) => id == null ? _form(const {'dil': 'tr', 'kapak': 'ekip'}) : Veriyle(anahtar: 'yazi$id', baslik: c('Yazı'), kose: 28, getir: () => sunucu.al('/seo/yazilar/$id'), ciz: (_, d, _) => _form(d['yazi']));
  Widget _form(J y) => FormSayfasi(
        baslik: id == null ? c('Yeni yazı') : c('Yazıyı düzenle'), alt: y['yayinda'] == true ? c('Yayında') : c('Taslak'), taslak: 'yazi$id',
        alanlar: [
          Alan('baslik', c('Google başlığı'), deger: y['baslik'], enCok: 120), Alan('aciklama', c('Google açıklaması'), tur: 'metin', deger: y['aciklama'], enCok: 320), Alan('icerik', c('Yazı'), tur: 'metin', deger: y['icerik'], enCok: 40000), Alan('_', c('Paragrafların arasında bir satır boş bırakın.'), tur: 'not'),
          Alan('dil', c('Yazının dili'), tur: 'secim', secenek: diller, deger: y['dil']), Alan('kapak', c('Kapak görseli'), tur: 'secim', secenek: {for (final k in kapaklar) k: c(_kapak[k] ?? k)}, deger: y['kapak']), Alan('adres', c('Adres'), gerekli: false, deger: y['adres']), Alan('yayinda', c('Sitede yayınla'), tur: 'kutu', deger: y['yayinda'] ?? false),
        ],
        kaydet: (v) async { await sunucu.gonder('/seo/yazilar${id == null ? '' : '/$id'}', {for (final e in v.entries) if (e.key != '_') e.key: e.value ?? '', 'yayinda': v['yayinda'] == true}); haber(v['yayinda'] == true ? c('Yazı yayında.') : c('Taslak kaydedildi.')); yenileHepsi(); await DugmeState.tikBekle(); gezgin.currentState!.pop(); },
        son: [if (id != null) kutu(Padding(padding: const EdgeInsets.fromLTRB(kenar, 14, kenar, 0), child: Kucuk(c('Yazıyı sil'), tur: 'kotu', simge: 'cop', basinca: () => eminMi(c('Yazı silinsin mi?'), '${y['baslik']}', () async { await sunucu.gonder('/seo/yazilar/$id/sil'); yenileHepsi(); gezgin.currentState!.pop(); }, c('Kalıcı olarak sil')))))],
      );
}

class Metinler extends StatefulWidget {
  const Metinler({super.key});
  @override
  State<Metinler> createState() => _MetinlerState();
}

class _MetinlerState extends State<Metinler> {
  static const _sayfa = {'home': 'Ana Sayfa', 'personel': 'Yabancı Personel', 'yonetici': 'Beyaz Yaka', 'rehber': 'Rehber'};
  String _d = 'tr', _ara = '';
  static String _sade(String s) => s.replaceAll(RegExp(r'\[\[|\]\]'), '').replaceAll(RegExp(r'\s*\|\s*'), ' ');
  void _duzenle(J m) => formAc(baslik: c('Metni düzenle'), alt: diller[_d], metin: _d == 'tr' ? null : _sade(m['tr']), dugme: c('Kaydet'), alanlar: [
        Alan('metin', c('Metin'), tur: 'metin', deger: m['metin'], enCok: 2000), if (RegExp(r'\{\w+\}|\[\[|\|').hasMatch(m['tr'])) Alan('_', c('Çift köşeli parantez içi vurgulu yazılır, | satır başı yapar. Süslü parantezleri olduğu gibi bırakın.'), tur: 'not'), if (m['degisti'] == true) Alan('_i', '${c('İlk hali')}: ${m['asil']}', tur: 'not'),
      ], gonder: (v) async { await sunucu.gonder('/seo/metinler/${m['no']}', {'metin': v['metin'], 'dil': _d}); haber(c('Kaydedildi. Sitede hemen göründü.')); yenileHepsi(); });
  @override
  Widget build(BuildContext context) => Veriyle(anahtar: 'metinler$_d', baslik: _kok ? '[[${c('Site metinleri')}]]' : c('Site metinleri'), kose: 28, sol: _kok ? benim() : null, getir: () async { final r = await Future.wait([sunucu.al('/seo/metinler', {'dil': _d}), sunucu.al('/seo/sayfalar', {'dil': _d})]); return {'metin': r[0]['liste'], 'sayfa': r[1]['liste']}; }, ciz: (context, d, yenile) {
        final k = sade(_ara), l = [for (final m in (d['metin'] as List).cast<J>()) if (k.isEmpty || sade('${m['metin']} ${m['tr']}').contains(k)) m];
        return Sayfa(baslik: _kok ? '[[${c('Site metinleri')}]]' : c('Site metinleri'), kose: 28, sol: _kok ? benim() : null, dipte: _kok ? dipPayi : 40, yenile: yenile, icerik: [
          const SliverToBoxAdapter(child: SizedBox(height: 20)), kutu(Haplar(secenek: diller, secili: _d, sec: (x) => setState(() => _d = x))),
          kutu(Bolum(c('Google görünümü'))),
          SliverList.list(children: [for (final s in (d['sayfa'] as List).cast<J>()) Satir(bas: const Yuvarlak('dunya', etiket: '', zemin: soluk, renk: koyuYesil), baslik: c(_sayfa[s['kod']] ?? '${s['kod']}'), alt: s['baslik'], sag: const Ikon('ok', boy: 16, renk: yaziAcik), basinca: () => formAc(baslik: c(_sayfa[s['kod']] ?? '${s['kod']}'), alt: diller[_d], dugme: c('Kaydet'), alanlar: [Alan('baslik', c('Google başlığı'), deger: s['baslik']), Alan('aciklama', c('Google açıklaması'), tur: 'metin', deger: s['aciklama'])], gonder: (v) async { await sunucu.gonder('/seo/sayfalar/${s['kod']}', {...v, 'dil': _d}); haber(c('Kaydedildi. Sitede hemen göründü.')); yenileHepsi(); }))]),
          kutu(Bolum(c('Metinler'))), kutu(Butun(child: AraKutusu(c('Sitede geçen bir kelime yazın'), (v) => setState(() => _ara = v)))), const SliverToBoxAdapter(child: SizedBox(height: 8)),
          if (l.isEmpty) kutu(Bos(c('Bu aramaya uyan metin yok.'), simge: 'ara')),
          SliverList.builder(itemCount: l.length, itemBuilder: (_, i) => Butun(child: Dokun(basinca: () => _duzenle(l[i]), kucul: .99, child: Padding(padding: const EdgeInsets.symmetric(horizontal: kenar, vertical: 11), child: Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(_sade(l[i]['metin']), maxLines: 3, overflow: TextOverflow.ellipsis, style: tip(15.5, w5)), if (_d != 'tr') Text(_sade(l[i]['tr']), maxLines: 1, overflow: TextOverflow.ellipsis, style: tip(13.5, FontWeight.w400, yaziAcik))])), if (l[i]['degisti'] == true) Padding(padding: const EdgeInsets.only(left: 10), child: Etiket(c('Değiştirildi'))), const Padding(padding: EdgeInsets.only(left: 10), child: Ikon('ok', boy: 16, renk: yaziAcik))]))))),
        ]);
      });
}
