// by-code yuEZ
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
export 'formlar.dart' show talepFormu;

class Talepler extends StatelessWidget {
  const Talepler({super.key});
  @override
  Widget build(BuildContext context) => Veriyle(anahtar: 'talepler', baslik: c('Talepler'), getir: () => sunucu.al('/talepler'), ciz: (context, d, yenile) {
        final l = (d['liste'] as List).cast<J>(), yetkili = oturum.rol != 'acenta';
        return Sayfa(baslik: c('Talepler'), sag: yetkili ? Yuvarlak('arti', etiket: c('Yeni talep'), zemin: gece, basinca: talepFormu) : null, yenile: yenile, icerik: [
          if (l.isEmpty) kutu(Bos(c('Henüz talep yok.'), simge: 'talepler')),
          SliverList.list(children: [for (final t in l) Opacity(opacity: t['acik'] == true ? 1 : .6, child: Kart(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [Expanded(child: Text(c(t['pozisyon']), style: tip(18, w7))), if (t['acik'] != true) Etiket(c('Kapalı'), tur: 'bej'), if (yetkili) Yuvarlak('diger', etiket: c('Diğer işlemler'), zemin: Colors.transparent, renk: yaziAcik, boy: 40, basinca: () => menuAc(c(t['pozisyon']), [if (t['acik'] == true) ('kalem', c('Düzenle'), () => talepFormu(t), false), ('kapali', t['acik'] == true ? c('Talebi kapat') : c('Yeniden aç'), () => dene(() async { await sunucu.gonder('/talepler/${t['id']}/durum'); yenileHepsi(); }), false)]))]),
            Text('${t['otel']}, ${t['sehir']}', style: tip(14.5, FontWeight.w400, yaziAcik)), const SizedBox(height: 14),
            Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [Text('${t['onayli']}', style: tip(26, w7)), Text(' / ${c('{n} kişi onaylandı', {'n': t['adet']})}', style: tip(15, w5, yaziAcik))]), const SizedBox(height: 8),
            ClipRRect(borderRadius: BorderRadius.circular(5), child: LinearProgressIndicator(value: ((t['onayli'] as int) / (t['adet'] as int)).clamp(0, 1), minHeight: 9, color: yesil, backgroundColor: buz)), const SizedBox(height: 14),
            Wrap(spacing: 16, runSpacing: 8, children: [for (final (s, m) in [if ((t['sunulan'] ?? 0) > 0) ('bekle', c('{n} onay bekliyor', {'n': t['sunulan']})), ('takvim', gun(t['baslangic'])), if ('${t['dil'] ?? ''}'.isNotEmpty) ('dil', dilAdlari(t['dil'])), if (t['lojman'] == true) ('yatak', c('Lojman var'))]) Row(mainAxisSize: MainAxisSize.min, children: [Ikon(s, boy: 18, renk: yesil), const SizedBox(width: 7), Text(m, style: tip(14))])]),
            if ('${t['aciklama'] ?? ''}'.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 13), child: Text(t['aciklama'], style: tip(15))),
          ])))]),
        ]);
      });
}
