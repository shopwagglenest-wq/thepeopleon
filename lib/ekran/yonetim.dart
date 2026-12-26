// by-code yuEZ
// Yönetim ekranları: ekip, belge listesi, site ayarları, yasal metinler, kayıtlar
import 'package:flutter/material.dart';
import '../arac.dart';
import '../oturum.dart';
import '../parca/kabartma.dart';
import '../parca/alan.dart';
import '../parca/ikon.dart';
import '../parca/parca.dart';
import '../parca/sayfa.dart';
import '../sunucu.dart';
import '../tema.dart';
import 'aday.dart';
import 'adaylar.dart';
import 'formlar.dart';
import 'ortak.dart';

Widget _not(String m) => kutu(Padding(padding: const EdgeInsets.fromLTRB(kenar, 20, kenar, 14), child: Text(m, style: tip(15, FontWeight.w400, yaziAcik))));

class Ekip extends StatelessWidget {
  const Ekip({super.key});
  static const _rol = {'admin': 'Yönetici', 'seo': 'SEO Editörü'};
  void _yeni() => formAc(baslik: c('Yeni kişi'), dugme: c('Kişiyi ekle'), alanlar: [Alan('ad', c('Ad soyad')), Alan('rol', c('Görevi'), tur: 'secim', secenek: {for (final e in _rol.entries) e.key: c(e.value)}), Alan('eposta', c('E-posta'), tur: 'eposta')], gonder: (v) async { final r = await sunucu.gonder('/ekip', v); yenileHepsi(); Future.delayed(const Duration(milliseconds: 260), () => linkGoster(r['adres'])); });
  void _is(J k, String is_) => dene(() async { final r = await sunucu.gonder('/ekip/${k['id']}/$is_'); r['adres'] == null ? yenileHepsi() : linkGoster(r['adres']); });
  @override
  Widget build(BuildContext context) => Veriyle(anahtar: 'ekip', baslik: c('Ekip'), kose: 28, getir: () => sunucu.al('/ekip'), ciz: (context, d, yenile) => Sayfa(baslik: c('Ekip'), kose: 28, yenile: yenile, sag: Yuvarlak('arti', etiket: c('Yeni kişi'), zemin: gece, basinca: _yeni), icerik: [
        _not(c('SEO editörü yalnız site yazılarını düzenler. Adayları, belgeleri ve başvuruları göremez.')),
        SliverList.list(children: [for (final k in (d['liste'] as List).cast<J>()) Satir(bas: Yuz.k(k), baslik: k['ad'], alt: k['eposta'], sag: k['aktif'] == true ? Etiket(c(_rol[k['rol']]!)) : Etiket(c('Kapalı'), tur: 'kotu'), basinca: () => menuAc(k['ad'], kisi: Yuz.k(k, boy: 52), [
              ('baglanti', k['hesap'] == true ? c('Şifre bağlantısı') : c('Davet bağlantısı al'), () => _is(k, 'davet'), false),
              if (k['iki'] == true && k['id'] != oturum.no) ('kalkan', c('İki adımı sıfırla'), () => _is(k, 'iki-adim'), false),
              if (k['id'] != oturum.no) ('kapali', k['aktif'] == true ? c('Hesabı kapat') : c('Hesabı aç'), () => _is(k, 'durum'), k['aktif'] == true),
            ]))]),
      ]));
}

class BelgeListesi extends StatelessWidget {
  const BelgeListesi({super.key});
  void _form([J? t]) => formAc(baslik: t == null ? c('Yeni belge') : c('Belgeyi düzenle'), dugme: t == null ? c('Belgeyi ekle') : c('Kaydet'), alanlar: [
        Alan('ad', c('Belgenin Türkçe adı'), deger: t?['ad'], enCok: 80), Alan('ulkeler', c('İsteyen ülkeler'), tur: 'coklu', secenek: ulkeSecenek(), deger: t == null ? <String>[] : [...t['ulkeler']]), Alan('_', c('Hiçbirini seçmezseniz belge bütün ülkelerden istenir.'), tur: 'not'),
        for (final e in diller.entries.skip(1)) Alan(e.key, e.value, gerekli: false, istege: false, deger: (t?['ceviri'] as Map?)?[e.key], enCok: 80), Alan('_2', c('Boş bıraktığınız dilde Türkçe adı görünür.'), tur: 'not'), Alan('otel', c('Otel de bu belgeyi görebilsin'), tur: 'kutu', deger: t?['otel'] ?? false),
      ], gonder: (v) async { await sunucu.gonder('/belge-turleri${t == null ? '' : '/${t['kod']}'}', {for (final e in v.entries) if (!e.key.startsWith('_')) e.key: e.value, 'otel': v['otel'] == true}); haber(c('Belge listesi güncellendi.')); yenileHepsi(); });
  @override
  Widget build(BuildContext context) => Veriyle(anahtar: 'belgeturleri', baslik: c('Belge Listesi'), kose: 28, getir: () => sunucu.al('/belge-turleri'), ciz: (context, d, yenile) => Sayfa(baslik: c('Belge Listesi'), kose: 28, yenile: yenile, sag: Yuvarlak('arti', etiket: c('Yeni belge'), zemin: gece, basinca: _form), icerik: [
        _not(c('Evrak Toplama adımındaki ve öncesindeki adaylardan bu belgeler istenir. Hepsi onaylanınca aday vize adımına geçer.')),
        SliverList.list(children: [for (final t in (d['liste'] as List).cast<J>()) () {
          Future<void> durum() async { await sunucu.gonder('/belge-turleri/${t['kod']}/durum'); haber(c('Belge listesi güncellendi.')); yenileHepsi(); }
          final acik = t['aktif'] == true, u = (t['ulkeler'] as List);
          return Satir(bas: Container(width: 50, height: 50, alignment: Alignment.center, decoration: acik ? const Kabartma.nane() : const Kabartma.sonuk(), child: Ikon(belgeSimge({'tur': t['kod']}), boy: 25, renk: acik ? koyuYesil : yaziAcik)), baslik: belgeAdi(t), alt: t['kod'] == 'cv' ? c('Her zaman istenir') : u.isEmpty ? c('Bütün ülkeler') : u.map((k) => ulke(k)).join(', '), altSatir: 2,
              sag: !acik ? Etiket(c('İstenmiyor'), tur: 'kotu') : t['otel'] == true ? Etiket(c('Otel görür')) : null,
              basinca: t['kod'] == 'cv' ? null : () => menuAc(belgeAdi(t), [if (acik) ('kalem', c('Düzenle'), () => _form(t), false), ('kapali', acik ? c('Listeden çıkar') : c('Listeye al'), () => acik ? eminMi(c('Listeden çıkar'), c('{ad} artık adaylardan istenmeyecek. Yüklenmiş dosyalar silinmez. Kalan belgeleri tamam olan adaylar vize adımına geçer.', {'ad': belgeAdi(t)}), durum) : dene(durum), acik)]));
        }()]),
      ]));
}

class Ayarlar extends StatelessWidget {
  const Ayarlar({super.key});
  @override
  Widget build(BuildContext context) => Veriyle(anahtar: 'ayarlar', baslik: c('Site Ayarları'), kose: 28, getir: () => sunucu.al('/ayarlar'), ciz: (context, d, yenile) {
        final a = d['ayar'] as J;
        Alan al(String k, String e, {String tur = 'yazi', bool g = false}) => Alan(k, e, tur: tur, gerekli: g, istege: false, deger: a[k]);
        return FormSayfasi(baslik: c('Site Ayarları'), on: [
          for (final (k, ad) in [('kvkk', 'KVKK Metni'), ('cerez', 'Çerez Politikası')]) kutu(Satir(bas: const Yuvarlak('dosya', etiket: '', zemin: soluk, renk: koyuYesil), baslik: c(ad), sag: const Ikon('ok', boy: 16, renk: yaziAcik), basinca: () => git(Yasal(k, c(ad))))), const SliverToBoxAdapter(child: SizedBox(height: 10)),
        ], alanlar: [
          Alan('_1', c('İletişim'), tur: 'bas'), if (d['ornek'] == true) Alan('_0', c('Şu an örnek numara görünüyor. Gerçek numarayı buraya yazın.'), tur: 'not'), al('telefon', c('Telefon'), tur: 'tel'), al('whatsapp', c('WhatsApp numarası'), tur: 'tel'), al('eposta', c('E-posta'), tur: 'eposta', g: true), al('adres', c('Adres'), g: true),
          Alan('_2', c('Sosyal medya'), tur: 'bas'), al('instagram', 'Instagram'), al('linkedin', 'LinkedIn'), al('youtube', 'YouTube'), al('facebook', 'Facebook'), Alan('_3', c('İŞKUR izin belgesi'), tur: 'bas'), al('iskur', c('Belge numarası')), al('iskurTarih', c('Belge tarihi')), al('iskurKarar', c('Karar sayısı')), al('iskurBas', c('İzin başlangıcı')), al('iskurBit', c('İzin bitişi')), al('iskurTel', c('İŞKUR Antalya telefonu'), tur: 'tel'), Alan('_4', c('Boş bıraktığınız bilgi sitede görünmez.'), tur: 'not'),
        ], kaydet: (v) async { await sunucu.gonder('/ayarlar', {for (final e in v.entries) if (!e.key.startsWith('_')) e.key: e.value ?? ''}); haber(c('Kaydedildi. Sitede hemen göründü.')); yenileHepsi(); });
      });
}

class Yasal extends StatefulWidget {
  const Yasal(this.kod, this.ad, {super.key});
  final String kod, ad;
  @override
  State<Yasal> createState() => _YasalState();
}

class _YasalState extends State<Yasal> {
  String _d = 'tr';
  @override
  Widget build(BuildContext context) => Veriyle(key: ValueKey(_d), anahtar: 'yasal${widget.kod}$_d', baslik: widget.ad, kose: 28, getir: () => sunucu.al('/ayarlar/yasal/${widget.kod}/$_d'), ciz: (context, y, yenile) {
        final yol = '/ayarlar/yasal/${widget.kod}/$_d', degisen = y['degisen'] as List, kalan = degisen.isEmpty ? const <String>[] : [for (final e in diller.entries) if (!degisen.contains(e.key)) e.value];
        return FormSayfasi(key: ValueKey('${y['degisti']}$_d'), baslik: widget.ad, alt: y['degisti'] == true ? c('Değiştirildi') : c('Sitede görünen bilgiler'), on: [
          kutu(Haplar(secenek: diller, secili: _d, sec: (k) => setState(() => _d = k))), const SliverToBoxAdapter(child: SizedBox(height: 14)), if (kalan.isNotEmpty) _not(c('Bu metin şu dillerde henüz değişmedi: {d}', {'d': kalan.join(', ')})),
        ], alanlar: [Alan('metin', c('Metin'), tur: 'metin', enCok: 40000, deger: y['metin']), Alan('_', c('Maddelerin arasında bir satır boş bırakın. **iki yıldız arası** kalın görünür, {isaret} yerine sitedeki e-posta adresi gelir.', {'isaret': '{posta}'}), tur: 'not')],
            kaydet: (v) async { await sunucu.gonder(yol, {'metin': v['metin']}); haber(c('Kaydedildi. Sitede hemen göründü.')); yenileHepsi(); },
            son: [if (y['degisti'] == true) kutu(Padding(padding: const EdgeInsets.fromLTRB(kenar, 14, kenar, 0), child: Kucuk(c('İlk metne dön'), basinca: () => eminMi(c('İlk metne dön'), c('Yaptığınız değişiklik silinir, sitenin ilk metni geri gelir.'), () async { await sunucu.gonder(yol, {'asil': true}); yenileHepsi(); }))))]);
      });
}

class Kayitlar extends StatelessWidget {
  const Kayitlar({super.key});
  @override
  Widget build(BuildContext context) => SonsuzListe<J>(anahtar: 'kayitlar', baslik: c('Kayıtlar'), bos: c('Henüz kayıt yok.'), getir: (sonra) => sunucu.al('/kayitlar', {'sonra': sonra}), ust: const [SizedBox(height: 20)],
      satir: (k) => Satir(bas: Yuz(k['ad'] ?? '', foto: k['foto'], biz: k['ad'] == null, boy: 44), baslik: c(k['olay']), altSatir: 3, alt: [if (k['aday'] != null) k['aday'], if ('${k['detay'] ?? ''}'.isNotEmpty) detay(k['detay']), '${k['ad'] ?? c('Silinen hesap')}, ${gunSaat(k['tarih'])}'].join('\n'), basinca: k['aday_id'] == null ? null : () => git(AdayEkrani(k['aday_id'], {'ad': k['aday']}))));
}
