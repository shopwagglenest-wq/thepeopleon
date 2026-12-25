// by-code yuEZ
import 'package:flutter/material.dart';
import '../arac.dart';
import '../oturum.dart';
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

final _simge = [(RegExp('mesaj', caseSensitive: false), 'mesajlar'), (RegExp('belge', caseSensitive: false), 'dosya'), (RegExp('başvuru', caseSensitive: false), 'basvurular'), (RegExp('uçuş|varış', caseSensitive: false), 'ucak'), (RegExp('[iİ]zin|onay', caseSensitive: false), 'muhur'), (RegExp('otel', caseSensitive: false), 'firmalar'), (RegExp('sil', caseSensitive: false), 'cop'), (RegExp('aday|cv', caseSensitive: false), 'kisi')];
String bildirimSimgesi(String olay) { for (final (k, s) in _simge) { if (k.hasMatch(olay)) return s; } return 'zil'; }

void bildirimeGit(J b) {
  final yol = '${b['yol'] ?? ''}', arama = RegExp(r'^/panel/arama/(\d+)$').firstMatch(yol), kisi = RegExp(r'havuz\?kisi=(\d+)').firstMatch(yol), firmaTarafi = ['admin', 'acenta', 'otel'].contains(oturum.rol);
  void kok(String s) { gezgin.currentState!.popUntil((r) => r.isFirst); sekme.value = s; }
  if (b['olay'] == 'Yeni mesaj' && (firmaTarafi || oturum.rol == 'personel')) { kok('mesajlar'); }
  else if (arama != null) { git(AramaIci(int.parse(arama[1]!), '')); }
  else if (kisi != null) { git(Kisi(int.parse(kisi[1]!), b['ad'] ?? b['ek'] ?? '')); }
  else if ((yol.startsWith('/panel/basvurular') || b['olay'] == 'Siteden yeni başvuru') && oturum.admin) { git(const Basvurular()); }
  else if (b['aday_id'] != null && firmaTarafi) { git(AdayEkrani(b['aday_id'], {'ad': b['ad'] ?? ''})); }
  else { kok('ana'); }
}

class Bildirimler extends StatelessWidget {
  const Bildirimler({super.key});
  @override
  Widget build(BuildContext context) => Veriyle(anahtar: 'bildirimler${oturum.ben?['id']}', baslik: c('Bildirimler'), getir: () async { final d = await sunucu.al('/bildirimler'); oturum.say(); return d; }, ciz: (context, d, yenile) {
        final l = (d['liste'] as List).cast<J>(), yeni = l.where((b) => b['okundu'] != true).toList(), eski = l.where((b) => b['okundu'] == true).toList();
        Widget satir(J b) => Satir(
              bas: Container(width: 50, height: 50, alignment: Alignment.center, decoration: BoxDecoration(color: b['okundu'] == true ? const Color(0xFFEDE8DB) : soluk, shape: BoxShape.circle), child: Ikon(bildirimSimgesi(b['olay']), boy: 23, renk: b['okundu'] == true ? yaziAcik : koyuYesil, dolu: true)),
              baslik: c(b['olay']), alt: b['ad'] ?? b['ek'], sag: Text(zaman(b['tarih']), style: tip(13, FontWeight.w400, b['okundu'] == true ? yaziAcik : yesil)), basinca: () => bildirimeGit(b));
        return Sayfa(baslik: c('Bildirimler'), kose: 28, yenile: yenile, icerik: [
          if (l.isEmpty) kutu(Bos(c('Yeni bildirim yok.'), simge: 'zil')),
          if (yeni.isNotEmpty) kutu(Bolum(c('Yeni'))), SliverList.list(children: yeni.map(satir).toList()),
          if (eski.isNotEmpty) kutu(Bolum(c('Daha önce'))), SliverList.list(children: eski.map(satir).toList()),
        ]);
      });
}
