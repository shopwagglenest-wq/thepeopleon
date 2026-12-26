// by-code yuEZ
import 'package:flutter/material.dart';
import '../arac.dart';
import '../oturum.dart';
import '../parca/parca.dart';
import '../parca/sayfa.dart';
import '../sunucu.dart';
import '../tema.dart';
import 'kabuk.dart';
import 'ortak.dart';
import 'sohbet.dart';

class Mesajlar extends StatelessWidget {
  const Mesajlar({super.key});
  @override
  Widget build(BuildContext context) => Veriyle(anahtar: 'mesajlar', baslik: '[[${c('Mesajlar')}]]', sol: benim(), sag: zil(), dipte: dipPayi, getir: () => sunucu.al('/mesajlar'), ciz: (context, d, yenile) {
        final l = (d['liste'] as List).cast<J>(), personel = oturum.rol == 'personel';
        return Sayfa(baslik: '[[${c('Mesajlar')}]]', sol: benim(), sag: zil(), dipte: dipPayi, yenile: yenile, icerik: [
          if (l.isEmpty) kutu(Bos(c('Henüz konuşma yok. Bir adayın ekranından mesaj yazabilirsiniz.'), simge: 'mesajlar')),
          SliverList.builder(itemCount: l.length, itemBuilder: (_, i) {
            final s = l[i], yeni = s['yeni'] == true, ad = personel ? karsi(s) : '${s['ad']}', alt = personel ? '' : karsi(s);
            return Satir(bas: personel ? const Yuz('', biz: true, boy: 54) : Yuz.k(s, boy: 54), baslik: ad, alt: '${alt.isEmpty ? '' : '$alt\n'}${s['metin']}', altSatir: 2, kalin: yeni, ustte: true, basinca: () => git(Sohbet(s['id'], baslik: ad, alt: alt)),
                sag: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [const SizedBox(height: 3), Text(zaman(s['tarih']), style: tip(13, FontWeight.w400, yeni ? yesil : yaziAcik)), const SizedBox(height: 8), Container(width: 11, height: 11, decoration: BoxDecoration(color: yeni ? yesil : Colors.transparent, shape: BoxShape.circle))]));
          }),
        ]);
      });
}
