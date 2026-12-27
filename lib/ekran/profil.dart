// by-code yuEZ
// Yönetici adayının kendi özgeçmişi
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
import 'formlar.dart';
import 'kabuk.dart';
import 'kamera.dart';
import 'ortak.dart';

class Profil extends StatefulWidget {
  const Profil({super.key});
  @override
  State<Profil> createState() => _ProfilState();
}

class _ProfilState extends State<Profil> {
  List<J>? _isler; // kaydedilene kadar burada durur
  void _is([int? i]) => formAc(baslik: c('İş deneyimi'), dugme: c('Tamam'), alanlar: [
        Alan('isletme', c('İşletme'), deger: i == null ? null : _isler![i]['isletme'], enCok: 160), Alan('gorev', c('Göreviniz'), deger: i == null ? null : _isler![i]['gorev'], enCok: 120), Alan('bas', c('Başlangıç yılı'), tur: 'sayi', enCok: 4, deger: i == null ? null : _isler![i]['bas']),
        Alan('bit', c('Bitiş yılı'), tur: 'sayi', enCok: 4, gerekli: false, deger: i == null ? null : _isler![i]['bit']), Alan('_', c('Hâlâ çalışıyorsanız bitiş yılını boş bırakın.'), tur: 'not'), Alan('aciklama', c('Sorumluluklarınız ve başarılarınız'), tur: 'metin', gerekli: false, deger: i == null ? null : _isler![i]['aciklama']),
      ], gonder: (v) async { final y = {for (final k in ['isletme', 'gorev', 'bas', 'bit', 'aciklama']) k: '${v[k] ?? ''}'}; setState(() => i == null ? _isler!.insert(0, y) : _isler![i] = y); haber(c('Kaydet düğmesine basınca özgeçmişinize işlenir.')); });

  @override
  Widget build(BuildContext context) => Veriyle(anahtar: 'profil', baslik: '[[${c('Özgeçmişim')}]]', kose: 28, alt: '\u00a0', sol: benim(), sag: zil(), dipte: dipPayi, getir: () => sunucu.al('/profil'), ciz: (context, p, yenile) {
        final tam = p['tam'] == true, cv = p['cv_adi'] as String?, isler = _isler ??= [for (final i in p['isler']) J.from(i)];
        Alan a(String k, String e, {String tur = 'yazi', bool g = true, int? n}) => Alan(k, c(e), tur: tur, gerekli: g, deger: p[k], enCok: n, secenek: tur == 'secim' ? oturum.yoneticiSecenek(p[k]) : null);
        return FormSayfasi(
          baslik: '[[${c('Özgeçmişim')}]]', alt: tam ? c('CV\'niz The PeopleOn ekibinde') : c('CV\'nizi tamamlayın'), sol: benim(), sag: zil(), dipte: dipPayi, taslak: 'profil${oturum.no}',
          on: [
            kutu(Padding(padding: const EdgeInsets.fromLTRB(kenar, 0, kenar, 16), child: Text(tam ? c('Size uygun bir pozisyon çıktığında buradan ve e-postayla haber veririz.') : c('Pozisyonunuzu ve telefonunuzu yazın, bir iş deneyimi ekleyin ya da CV dosyanızı yükleyin. Ekibimiz ancak o zaman sizi otellere önerebilir.'), style: tip(15, FontWeight.w400, yaziAcik)))),
            kutu(Kart(child: Row(children: [
              Container(width: 48, height: 48, alignment: Alignment.center, decoration: cv == null ? const Kabartma.uyari() : const Kabartma.nane(), child: Ikon('dosya', boy: 24, renk: cv == null ? sariKoyu : koyuYesil)), const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(c('CV dosyası'), style: tip(16.5, w6)), Text(cv ?? c('PDF, Word ya da fotoğraf yükleyebilirsiniz.'), maxLines: 2, overflow: TextOverflow.ellipsis, style: tip(13.5, FontWeight.w400, yaziAcik))])), const SizedBox(width: 8),
              Kucuk(cv == null ? c('Yükle') : c('Diğer'), basinca: () { Future<void> y() async { final d = await belgeSor(c('CV dosyası')); if (d != null) await dene(() async { await sunucu.yukle('/profil/cv', d, alan: 'cv'); yenileHepsi(); }, 'CV yüklendi.'); } cv == null ? y() : menuAc(c('CV dosyası'), [('goz', c('Aç'), () => belgeAc('/profil/cv'), false), ('yukle', c('Tekrar yükle'), y, false)]); }),
            ]))),
            kutu(Bolum(c('İş deneyimi'), sag: c('Ekle'), basinca: _is)),
            if (isler.isEmpty) kutu(Padding(padding: const EdgeInsets.symmetric(horizontal: kenar), child: Text(c('Henüz iş deneyimi eklemediniz.'), style: tip(15, FontWeight.w400, yaziAcik)))),
            if (isler.isNotEmpty) kutu(SatirKarti([for (final (i, x) in isler.indexed) Satir(yan: 16, bas: Yuz('${x['isletme']}', simge: 'firmalar'), baslik: '${x['gorev']}', alt: '${x['isletme']}, ${x['bas']} – ${'${x['bit'] ?? ''}'.isEmpty ? c('sürüyor') : x['bit']}', sag: const Ikon('kalem', boy: 19, renk: yaziAcik), basinca: () => menuAc('${x['gorev']}', [('kalem', c('Düzenle'), () => _is(i), false), ('cop', c('Bu işi kaldır'), () { setState(() => _isler!.removeAt(i)); haber(c('Kaydet düğmesine basınca özgeçmişinize işlenir.')); }, true)]))])),
            const SliverToBoxAdapter(child: SizedBox(height: 10)),
          ],
          alanlar: [
            Alan('_1', c('Siz'), tur: 'bas'), a('ad', 'Ad soyad', n: 120), a('telefon', 'Telefon', tur: 'tel', n: 30), a('pozisyon', 'Mesleğiniz / Pozisyonunuz', tur: 'secim'), a('sehir', 'Yaşadığınız şehir', n: 80), a('deneyim', 'Deneyim (yıl)', tur: 'sayi', n: 2), a('dil', 'Bildiğiniz diller ve düzeyi', n: 120), a('ozet', 'Kendinizi kısaca anlatın', tur: 'metin', n: 2000),
            a('egitim', 'Eğitim ve sertifikalar', tur: 'metin'), Alan('_2', c('Beklentiniz'), tur: 'bas'), a('ucret', 'Ücret beklentisi', n: 120), a('musait', 'Ne zaman başlayabilirsiniz?', n: 120), a('acik', 'Yeni iş tekliflerine açığım', tur: 'kutu'),
            Alan('_3', c('Bilgilerimi kim görür?'), tur: 'bas'), Alan('_4', c('CV\'nizi The PeopleOn ekibi görür. Telefonunuz ve e-postanız otellere gösterilmez, ama CV dosyanızın içinde yazıyorsa otel onları dosyada görür.'), tur: 'not'), a('paylasim', 'The PeopleOn, uygun gördüğü otellere CV\'mi bana ayrıca sormadan gönderebilir.', tur: 'kutu'), Alan('_5', c('İşaretlemezseniz her otel için önce sizden onay isteriz.'), tur: 'not'),
          ],
          kaydet: (v) async { await sunucu.gonder('/profil', {for (final e in v.entries) if (!e.key.startsWith('_')) e.key: e.value ?? '', 'acik': v['acik'] == true, 'paylasim': v['paylasim'] == true, 'isler': _isler}); _isler = null; haber(c('Özgeçmişiniz kaydedildi.')); yenileHepsi(); },
        );
      });
}
