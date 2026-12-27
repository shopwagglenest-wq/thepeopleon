// by-code yuEZ
import 'package:flutter/material.dart';
import '../arac.dart';
import '../oturum.dart';
import '../parca/alan.dart';
import '../parca/ikon.dart';
import '../parca/kabartma.dart';
import '../parca/parca.dart';
import '../parca/sayfa.dart';
import '../sunucu.dart';
import '../tema.dart';
import 'adaylar.dart';
import 'formlar.dart';
import 'ortak.dart';
export 'formlar.dart' show talepFormu;

String get talepAdi => switch (oturum.rol) { 'acenta' => 'Açık işler', 'otel' => 'Taleplerim', _ => 'Talepler' };

class Talepler extends StatefulWidget {
  const Talepler({super.key});
  @override
  State<Talepler> createState() => _TaleplerState();
}

class _TaleplerState extends State<Talepler> {
  String _ara = '';
  @override
  Widget build(BuildContext context) => Veriyle(anahtar: 'talepler', baslik: c(talepAdi), getir: () => sunucu.al('/talepler'), ciz: (context, d, yenile) {
        final hepsi = (d['liste'] as List).cast<J>(), yetkili = oturum.rol != 'acenta', a = sade(_ara), l = [for (final t in hepsi) if (a.isEmpty || sade('${c(t['pozisyon'])} ${t['otel']} ${t['sehir']}').contains(a)) t];
        return Sayfa(baslik: c(talepAdi), sag: yetkili ? Yuvarlak('arti', etiket: c('Yeni talep'), zemin: gece, basinca: talepFormu) : null, yenile: yenile, icerik: [
          if (hepsi.length > 1) kutu(Padding(padding: const EdgeInsets.only(bottom: 14), child: AraKutusu(c(oturum.rol == 'otel' ? 'Pozisyon' : 'Meslek, otel veya şehir'), (v) => setState(() => _ara = v)))),
          if (l.isEmpty) kutu(Bos(hepsi.isEmpty ? c('Henüz talep yok.') : c('Bu aramaya uyan talep yok.'), simge: 'talepler')),
          SliverList.list(children: [for (final t in l) TalepKarti(t, key: ValueKey(t['id']))]),
        ]);
      });
}

Widget _menu(J t) => Yuvarlak('diger', etiket: c('Diğer işlemler'), zemin: Colors.transparent, renk: yaziAcik, boy: 40, basinca: () => menuAc(c(t['pozisyon']), [if (t['acik'] == true) ('kalem', c('Düzenle'), () => talepFormu(t), false), ('kapali', t['acik'] == true ? c('Talebi kapat') : c('Yeniden aç'), () => dene(() async { await sunucu.gonder('/talepler/${t['id']}/durum'); yenileHepsi(); }), false)]));

// Talep kartı: kaç kişi arandığı en öndedir
class TalepKarti extends StatelessWidget {
  const TalepKarti(this.t, {super.key});
  final J t;
  @override
  Widget build(BuildContext context) {
    final acenta = oturum.rol == 'acenta', otel = oturum.rol == 'otel', acik = t['acik'] == true, n = t['adet'] as int, tamam = t['onayli'] as int;
    return Opacity(opacity: acik ? 1 : .6, child: Kart(ic: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        otel ? ExcludeSemantics(child: Container(width: 52, height: 52, alignment: Alignment.center, decoration: const Kabartma.nane(r: 17), child: const Ikon('talepler', boy: 26, renk: koyuYesil))) : HarfKutusu(t['otel']), const SizedBox(width: 13),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(c(t['pozisyon']), style: tip(17.5, w7)), Text(otel ? t['sehir'] : '${t['otel']}, ${t['sehir']}', style: tip(14.5, FontWeight.w400, yaziAcik))])),
        if (!acenta) _menu(t),
      ]),
      const SizedBox(height: 14),
      Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, spacing: 12, children: [
        Text(!acik ? c('Kapalı') : tamam >= n ? c('Kadro tamam') : c('{n} kişi aranıyor', {'n': n - tamam}), style: tip(18, w7)), Text(c('{a} kişiden {n} kişi tamam', {'a': n, 'n': tamam}), style: tip(14, FontWeight.w400, yaziAcik)),
      ]),
      const SizedBox(height: 8), ClipRRect(borderRadius: BorderRadius.circular(5), child: LinearProgressIndicator(value: (tamam / n).clamp(0, 1), minHeight: 8, color: yesil, backgroundColor: buz)), const SizedBox(height: 12),
      BilgiSatiri([if ((t['sunulan'] ?? 0) > 0) ('bekle', c('{n} onay bekliyor', {'n': t['sunulan']})), ('takvim', gun(t['baslangic'])), if ('${t['dil'] ?? ''}'.isNotEmpty) ('dil', dilAdlari(t['dil'])), if (t['lojman'] == true) ('yatak', c('Lojman var'))]),
      if ('${t['aciklama'] ?? ''}'.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 11), child: Text(t['aciklama'], style: tip(15))),
      if (acenta) Padding(padding: const EdgeInsets.only(top: 14), child: Dugme(c('Aday öner'), simge: 'adaylar', boy: 54, is_: () { adayOner(t); })),
    ])));
  }
}
