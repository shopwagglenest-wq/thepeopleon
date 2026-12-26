// by-code yuEZ
import 'package:flutter/material.dart';
import '../arac.dart';
import '../oturum.dart';
import '../parca/kabartma.dart';
import '../parca/ikon.dart';
import '../parca/parca.dart';
import '../parca/sayfa.dart';
import '../sunucu.dart';
import '../tema.dart';
import 'aday.dart';
import 'arama.dart';
import 'basvurular.dart';
import 'havuz.dart';
import 'kabuk.dart';
import 'talepler.dart';

// Olayın adımı neyse simgesi de odur, ilk uyan geçerlidir
final _simge = [for (final (k, s) in const [
  ('mesaj', 'mesajlar'), ('redd|olumsuz|bitti|kapat', 'ret'), ('sil', 'cop'), ('mülakat|görüşme', 'gorusme'), ('vize', 'vize'), ('bakanlık', 'banka'), ('uçuş|varış|transfer', 'ucak'), ('otel', 'firmalar'), ('belge|evrak', 'belgeler'),
  ('[iİ]zin|izni|onay', 'muhur'), ('başvuru', 'basvurular'), ('talep', 'talepler'), ('arama', 'arama'), ('giriş|şifre|hesap', 'kalkan'), ('aday|cv|üye', 'kisi'),
]) (RegExp(k, caseSensitive: false), s)];
String bildirimSimgesi(String olay) { for (final (k, s) in _simge) { if (k.hasMatch(olay)) return s; } return 'zil'; }

void bildirimeGit(J b) {
  final yol = '${b['yol'] ?? ''}', arama = RegExp(r'^/panel/arama/(\d+)$').firstMatch(yol), kisi = RegExp(r'havuz\?kisi=(\d+)').firstMatch(yol), firmaTarafi = ['admin', 'acenta', 'otel'].contains(oturum.rol);
  void kok(String s) { gezgin.currentState!.popUntil((r) => r.isFirst); sekme.value = s; }
  if (b['olay'] == 'Yeni mesaj' && (firmaTarafi || oturum.rol == 'personel')) { kok('mesajlar'); }
  else if (arama != null) { git(AramaIci(int.parse(arama[1]!), '')); }
  else if (kisi != null) { git(Kisi(int.parse(kisi[1]!), b['ad'] ?? b['ek'] ?? '')); }
  else if ((yol.startsWith('/panel/basvurular') || b['olay'] == 'Siteden yeni başvuru') && oturum.admin) { git(const Basvurular()); }
  else if (yol == '/panel/talepler' && firmaTarafi) { git(const Talepler()); }
  else if (b['aday_id'] != null && firmaTarafi) { git(AdayEkrani(b['aday_id'], {'ad': b['ad'] ?? ''})); }
  else { kok('ana'); }
}

class Bildirimler extends StatelessWidget {
  const Bildirimler({super.key});
  @override
  Widget build(BuildContext context) => Veriyle(anahtar: 'bildirimler${oturum.ben?['id']}', baslik: c('Bildirimler'), kose: 28, getir: () async { final d = await sunucu.al('/bildirimler'); oturum.say(); return d; }, ciz: (context, d, yenile) {
        final l = (d['liste'] as List).cast<J>(), yeni = l.where((b) => b['okundu'] != true).toList(), eski = l.where((b) => b['okundu'] == true).toList();
        // Okunmamış olanın yuvarlağı yeşil, yazısı kalındır
        Widget satir(J b) {
          final okundu = b['okundu'] == true, simge = bildirimSimgesi(b['olay']), kotu = simge == 'ret' || simge == 'cop';
          return Satir(
              yan: 16, kalin: !okundu,
              bas: Container(width: 50, height: 50, alignment: Alignment.center, decoration: kotu ? const Kabartma.pembe() : okundu ? const Kabartma.cam() : const Kabartma.nane(), child: Ikon(simge, boy: 26, renk: kotu ? kirmizi : koyuYesil)),
              baslik: c(b['olay']), alt: b['ad'] ?? b['ek'], basinca: () => bildirimeGit(b),
              sag: Row(mainAxisSize: MainAxisSize.min, children: [
                Text(zaman(b['tarih']), style: tip(13.5, okundu ? w5 : w6, okundu ? yaziAcik : koyuYesil)),
                if (!okundu) Container(width: 9, height: 9, margin: const EdgeInsets.only(left: 8), decoration: const BoxDecoration(color: yesil, shape: BoxShape.circle)),
              ]));
        }
        return Sayfa(baslik: c('Bildirimler'), kose: 28, yenile: yenile, icerik: [
          if (l.isEmpty) kutu(Bos(c('Yeni bildirim yok.'), simge: 'zil')),
          if (yeni.isNotEmpty) kutu(Bolum(c('Yeni'))),
          if (yeni.isNotEmpty) kutu(SatirKarti(yeni.map(satir).toList())),
          if (eski.isNotEmpty) kutu(Bolum(c('Daha önce'))),
          if (eski.isNotEmpty) kutu(SatirKarti(eski.map(satir).toList())),
        ]);
      });
}
