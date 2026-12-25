// by-code yuEZ
// Yönetici adayları havuzu ve özgeçmiş ekranı. Otel yalnız kendisine sunulanı açabilir, iletişim bilgisi görmez.
import 'package:flutter/material.dart';
import '../arac.dart';
import '../oturum.dart';
import '../parca/alan.dart';
import '../parca/parca.dart';
import '../parca/sayfa.dart';
import '../sunucu.dart';
import '../tema.dart';
import 'adaylar.dart';
import 'formlar.dart';
import 'ortak.dart';
export 'formlar.dart' show havuzFormu;

class Havuz extends StatefulWidget {
  const Havuz({super.key});
  @override
  State<Havuz> createState() => _HavuzState();
}

class _HavuzState extends State<Havuz> {
  String _ara = '', _hazir = '';
  @override
  Widget build(BuildContext context) => SonsuzListe<J>(
        anahtar: 'havuz$_hazir|$_ara', baslik: c('Yönetici havuzu'), bos: c('Bu aramaya uyan aday yok.'), sag: Yuvarlak('arti', etiket: c('Yeni aday'), zemin: gece, basinca: havuzFormu), getir: (sonra) => sunucu.al('/havuz', {'ara': _ara, 'hazir': _hazir, 'sonra': sonra}),
        ust: [AraKutusu(c('Ad, pozisyon veya şehir'), (v) => setState(() => _ara = v)), const SizedBox(height: 12), Haplar(secenek: {'': c('Hepsi'), '1': c('CV\'si hazır olanlar')}, secili: _hazir, sec: (k) => setState(() => _hazir = k)), const SizedBox(height: 8)],
        satir: (y) => Kaydir(eylemler: [('gonder', c('Gönder'), yesil, () => dene(() async => oteleGonder(await sunucu.al('/havuz/${y['id']}'))))], child: Satir(bas: Yuz(y['ad']), baslik: y['ad'], alt: ['${y['pozisyon']}'.isEmpty ? c('Pozisyon yazılmamış') : y['pozisyon'], if ('${y['sehir'] ?? ''}'.isNotEmpty) y['sehir']].join(', '), basinca: () => git(Kisi(y['id'], y['ad'])),
            sag: y['acik'] != true ? Etiket(c('İş aramıyor'), tur: 'kotu') : y['tam'] != true ? Etiket(c('CV eksik'), tur: 'sari') : Etiket((y['surec'] ?? 0) > 0 ? c('{n} aramada', {'n': y['surec']}) : c('CV\'si hazır')))),
      );
}

class Kisi extends StatelessWidget {
  const Kisi(this.id, this.ad, {super.key});
  final int id;
  final String ad;
  @override
  Widget build(BuildContext context) => Veriyle(anahtar: 'kisi$id', baslik: ad, getir: () => sunucu.al('/havuz/$id'), ciz: (context, y, yenile) {
        final admin = oturum.admin, tel = '${y['telefon'] ?? ''}', posta = '${y['eposta'] ?? ''}', cv = y['cv_adi'] != null, poz = '${y['pozisyon'] ?? ''}';
        final kisayol = <(String, String, VoidCallback)>[if (tel.isNotEmpty) ('telefon', c('Ara'), () => ara(tel)), if (posta.isNotEmpty) ('posta', c('E-posta'), () => postaYaz(posta)), if (cv) ('dosya', 'CV', () => belgeAc('/havuz/$id/cv'))];
        List<Widget> bolum(String b, dynamic m) => '${m ?? ''}'.isEmpty ? const [] : [kutu(Bolum(c(b))), kutu(Padding(padding: const EdgeInsets.symmetric(horizontal: kenar), child: Text('$m', style: tip(16, FontWeight.w400, yazi, 1.5))))];
        return Sayfa(
          baslik: y['ad'], ortada: true, baslikYeri: 58, baslikBoy: 25, alt: poz.isEmpty ? c('Pozisyon yazılmamış') : poz, ustBoy: kisayol.isEmpty ? 10 : 118, kose: 30, yenile: yenile, dipte: admin && poz.isNotEmpty ? 110 : 40,
          dip: admin && poz.isNotEmpty ? Dugme(c('Otele gönder'), simge: 'firmalar', is_: () => oteleGonder(y)) : null,
          sag: !admin ? null : Yuvarlak('diger', etiket: c('Diğer işlemler'), zemin: gece, basinca: () => menuAc(y['ad'], kisi: y['ad'], [
                ('baglanti', y['uye'] == true ? c('Şifre bağlantısı') : c('Üyeliğe davet et'), () => dene(() async => linkGoster((await sunucu.gonder('/havuz/$id/davet'))['adres'])), false),
                ('cop', c('Sil'), () => eminMi(c('Aday silinsin mi?'), c('Kişinin üyeliği, bilgileri, CV\'si ve aramalardaki kayıtları kalıcı olarak silinir.'), () async { await sunucu.gonder('/havuz/$id/sil'); yenileHepsi(); gezgin.currentState!.pop(); }, c('Kalıcı olarak sil')), true),
              ])),
          ust: Stack(clipBehavior: Clip.none, children: [
            Positioned(left: 0, right: 0, top: -190, child: Center(child: Container(padding: const EdgeInsets.all(5), decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: orta, width: 3)), child: Yuz(y['ad'], boy: 90)))),
            Positioned.fill(top: 14, child: Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [for (final (s, a, f) in kisayol) SizedBox(width: 90, child: Column(children: [Yuvarlak(s, etiket: a, boy: 56, basinca: f), const SizedBox(height: 7), ExcludeSemantics(child: Text(a, style: tip(13.5, w6, Colors.white)))]))])),
          ]),
          icerik: [
            if (admin) kutu(Padding(padding: const EdgeInsets.fromLTRB(kenar, 22, kenar, 0), child: Wrap(spacing: 8, runSpacing: 8, children: [Etiket(y['paylasim'] == true ? c('Otele doğrudan gönderilebilir') : c('Her otel için onay ister'), tur: y['paylasim'] == true ? '' : 'sari'), if (!cv) Etiket(c('CV dosyası yüklenmemiş.'), tur: 'bej')]))),
            ...bolum('Özet', y['ozet']),
            if ((y['isler'] as List).isNotEmpty) ...[kutu(Bolum(c('İş deneyimi'))), kutu(Gecmis([for (final i in y['isler']) ('${i['gorev']}, ${i['isletme']}', i['aciklama'], '${i['bas']} – ${'${i['bit'] ?? ''}'.isEmpty ? c('sürüyor') : i['bit']}')]))],
            ...bolum('Eğitim ve sertifikalar', y['egitim']),
            kutu(Bolum(c('Bilgiler'))), kutu(Bilgiler([(c('Şehir'), y['sehir']), (c('Deneyim'), c('{n} yıl', {'n': y['deneyim']})), (c('Konuştuğu diller'), '${y['dil'] ?? ''}'.isEmpty ? null : dilAdlari(y['dil'])), (c('Ücret beklentisi'), y['ucret']), (c('Ne zaman başlayabilir'), y['musait']), (c('E-posta'), posta), (c('Telefon'), tel)])),
          ],
        );
      });
}
