// by-code yuEZ
// Sitedeki formdan gelen başvurular
import 'package:flutter/material.dart';
import '../arac.dart';
import '../parca/alan.dart';
import '../parca/butun.dart';
import '../parca/kabartma.dart';
import '../parca/parca.dart';
import '../parca/sayfa.dart';
import '../sunucu.dart';
import '../tema.dart';
import 'aday.dart';
import 'adaylar.dart';
import 'formlar.dart';
import 'ortak.dart';

const _tur = {'isveren': 'İşveren', 'yonetici': 'Yönetici talebi', 'aday': 'Aday'}, _durum = {'yeni': 'Yeni', 'bakildi': 'Bakıldı', 'arsiv': 'Arşiv'};

class Basvurular extends StatefulWidget {
  const Basvurular({super.key});
  @override
  State<Basvurular> createState() => _BasvurularState();
}

class _BasvurularState extends State<Basvurular> {
  String _d = 'yeni', _t = '';
  Future<void> _tasi(J b, String d) => dene(() async { await sunucu.gonder('/basvurular/${b['id']}/durum', {'durum': d}); yenileHepsi(); }, d == 'arsiv' ? 'Arşivlendi' : 'Taşındı');

  // Başvurunun asıl işi: aday sürece alınır, işveren firma olur
  (String, String, VoidCallback) _is(J b) => b['aday_id'] != null ? (c('Adayı aç'), 'kisi', () => git(AdayEkrani(b['aday_id'], b)))
      : b['tur'] == 'aday' ? (c('Sürece al'), 'surec', () => yeniAday({'ad': b['ad'], 'eposta': b['eposta'], 'telefon': b['telefon']}, '/basvurular/${b['id']}/aday'))
      : (c('Firma olarak ekle'), 'firmalar', () => yeniFirma({'kisi': b['ad'], 'eposta': b['eposta'], 'telefon': b['telefon']}, 'otel'));
  // Yalnız başvurusu olan türler, yanında sayısıyla. Liste tek sayfaya sığmıyorsa sayı yazılmaz.
  Map<String, String> _haplar() {
    final h = onbellek['basvurular$_d'], l = (h?['liste'] as List? ?? const []), tam = h != null && h['sonra'] == null;
    int n(String t) => l.where((b) => b['tur'] == t).length;
    return {'': c('Hepsi'), for (final e in _tur.entries) if (!tam || _t == e.key || n(e.key) > 0) e.key: tam ? '${c(e.value)} ${n(e.key)}' : c(e.value)};
  }

  void _ac(J b) {
    final (ad, simge, yap) = _is(b);
    Widget kisayol(String s, String ad, VoidCallback f) => Expanded(child: Column(children: [Yuvarlak(s, etiket: ad, zemin: acik, renk: koyuYesil, boy: 50, basinca: f), const SizedBox(height: 8), ExcludeSemantics(child: Text(ad, maxLines: 1, textAlign: TextAlign.center, overflow: TextOverflow.ellipsis, style: tip(13, w6)))]));
    pencere<void>((p) => ButunAlan(alt: MediaQuery.paddingOf(p).bottom + 18, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          PencereBasi(b['ad'], alt: '${c(_tur[b['tur']]!)}, ${dilAdlari(b['dil'])}, ${gunSaat(b['tarih'])}', kisi: Yuz(b['ad'], boy: 52, simge: b['tur'] == 'isveren' ? 'firmalar' : null)),
          Kart(ic: const EdgeInsets.fromLTRB(6, 16, 6, 14), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            kisayol('telefon', c('Ara'), () => ara(b['telefon'])), kisayol('posta', c('E-posta'), () => postaYaz(b['eposta'])), if (b['cv_adi'] != null) kisayol('dosya', 'CV', () => belgeAc('/basvurular/${b['id']}/cv')),
            for (final d in _durum.keys) if (d != b['durum'] && d != 'yeni') kisayol(d == 'arsiv' ? 'arsiv' : 'tik', d == 'arsiv' ? c('Arşivle') : c('Bakıldı'), () { Navigator.pop(p); _tasi(b, d); }),
          ])),
          Kart(child: Text('${b['mesaj']}', style: tip(16, FontWeight.w400, yazi, 1.5))),
          Bilgiler([(c('Telefon'), b['telefon']), (c('E-posta'), b['eposta'])]),
          Padding(padding: const EdgeInsets.symmetric(horizontal: kenar), child: Column(children: [
            Butun(child: Dugme(ad, simge: simge, is_: () { Navigator.pop(p); yap(); })),
            if (b['tur'] == 'aday' && b['aday_id'] == null) Butun(child: Padding(padding: const EdgeInsets.only(top: 10), child: Dugme(c('Yönetici havuzuna al'), simge: 'ekip', renk: bej, yaziRengi: yazi, is_: () { Navigator.pop(p); havuzFormu(b, '/basvurular/${b['id']}/havuz'); }))),
            Butun(child: Padding(padding: const EdgeInsets.only(top: 10), child: Dugme(c('Başvuruyu sil'), renk: pembe, yaziRengi: kirmizi, simge: 'cop', is_: () { Navigator.pop(p); eminMi(c('Başvuruyu sil'), c('{ad} adlı kişinin başvurusu ve CV\'si kalıcı olarak silinir.', {'ad': b['ad']}), () async { await sunucu.gonder('/basvurular/${b['id']}/sil'); yenileHepsi(); }, c('Kalıcı olarak sil')); }))),
          ])),
        ])));
  }

  @override
  Widget build(BuildContext context) => SonsuzListe<J>(
        anahtar: 'basvurular$_d$_t', baslik: c('Başvurular'), bos: c('Burada başvuru yok.'), getir: (sonra) => sunucu.al('/basvurular', {'durum': _d, 'tur': _t, 'sonra': sonra}),
        ustCiz: (ilk) { final s = ilk?['sayilar'] as J? ?? {}; return [Bolmeli(secenek: {for (final e in _durum.entries) e.key: '${c(e.value)} ${s[e.key] ?? 0}'}, secili: _d, sec: (k) => setState(() => _d = k)), const SizedBox(height: 12), Haplar(secenek: _haplar(), secili: _t, sec: (k) => setState(() => _t = k)), const SizedBox(height: 14)]; },
        satir: (b) {
          final (ad, simge, yap) = _is(b);
          return Butun(key: ValueKey(b['id']), child: Padding(padding: const EdgeInsets.fromLTRB(kenar, 0, kenar, 12), child: Kaydir(
            eylemler: [('telefon', c('Ara'), orta, () => ara(b['telefon'])), if (b['durum'] != 'bakildi') ('tik', c('Bakıldı'), yesil, () => _tasi(b, 'bakildi')), if (b['durum'] != 'arsiv') ('arsiv', c('Arşivle'), gece, () => _tasi(b, 'arsiv'))],
            child: YuksekKart(ic: const EdgeInsets.all(14), basinca: () => _ac(b), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Yuz(b['ad'], boy: 52, kare: true, simge: b['tur'] == 'isveren' ? 'firmalar' : null), const SizedBox(width: 13),
                Expanded(child: Padding(padding: const EdgeInsets.only(top: 3), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(b['ad'], maxLines: 2, overflow: TextOverflow.ellipsis, style: tip(17, w6)), Text(c(_tur[b['tur']]!), style: tip(14, FontWeight.w400, yaziAcik))]))), const SizedBox(width: 10),
                Padding(padding: const EdgeInsets.only(top: 5), child: Text(zaman(b['tarih']), style: tip(13, FontWeight.w400, yaziAcik))),
              ]),
              Padding(padding: const EdgeInsets.only(top: 11), child: Text('${b['mesaj']}', maxLines: 3, overflow: TextOverflow.ellipsis, style: tip(15, FontWeight.w400, yazi, 1.45))),
              if (b['durum'] != 'arsiv') Padding(padding: const EdgeInsets.only(top: 13), child: Dugme(ad, simge: simge, boy: 54, is_: yap)),
            ])),
          )));
        },
      );
}
