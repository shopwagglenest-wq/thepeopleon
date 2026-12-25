// by-code yuEZ
import 'package:flutter/material.dart';
import '../arac.dart';
import '../parca/alan.dart';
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
  @override
  Widget build(BuildContext context) => Veriyle(anahtar: 'firmalar', baslik: c('Firmalar'), getir: () => sunucu.al('/firmalar'), ciz: (context, d, yenile) {
        final l = [for (final f in (d['liste'] as List).cast<J>()) if (f['tur'] == _tur) f];
        return Sayfa(baslik: c('Firmalar'), yenile: yenile, sag: Yuvarlak('arti', etiket: c('Yeni firma'), zemin: gece, basinca: yeniFirma), icerik: [
          kutu(Bolmeli(secenek: {'otel': c('Oteller'), 'acenta': c('Acentalar')}, secili: _tur, sec: (k) => setState(() => _tur = k))), const SliverToBoxAdapter(child: SizedBox(height: 14)),
          SliverList.list(children: [for (final f in l) Kaydir(eylemler: [if ('${f['telefon'] ?? ''}'.isNotEmpty) ('telefon', c('Ara'), orta, () => ara(f['telefon'])), if (f['kisi_id'] != null) ('kalem', c('Düzenle'), yesil, () => firmaDuzenle(f))], child: Satir(bas: Yuz(f['ad'], simge: 'firmalar'), baslik: f['ad'], altSatir: 2, alt: '${f['sehir']}, ${ulke(f['ulke'])}\n${f['kisi'] ?? c('Hesabı yok')}', sag: f['kisi_id'] != null && f['aktif'] != true ? Etiket(c('Kapalı'), tur: 'kotu') : Etiket(c('{n} aday', {'n': f['aday']})), basinca: () => _menu(f)))]),
        ]);
      });
}
