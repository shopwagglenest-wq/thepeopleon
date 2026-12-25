// by-code yuEZ
// Sitedeki formdan gelen başvurular
import 'package:flutter/material.dart';
import '../arac.dart';
import '../parca/alan.dart';
import '../parca/butun.dart';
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

  void _ac(J b) {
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
            if (b['aday_id'] != null) Butun(child: Dugme(c('Adayı aç'), simge: 'kisi', is_: () { Navigator.pop(p); git(AdayEkrani(b['aday_id'], b)); }))
            else if (b['tur'] == 'aday') Butun(child: Dugme(c('Sürece al'), simge: 'surec', is_: () { Navigator.pop(p); yeniAday({'ad': b['ad'], 'eposta': b['eposta'], 'telefon': b['telefon']}, '/basvurular/${b['id']}/aday'); }))
            else Butun(child: Dugme(c('Firma olarak ekle'), simge: 'firmalar', is_: () { Navigator.pop(p); yeniFirma({'kisi': b['ad'], 'eposta': b['eposta'], 'telefon': b['telefon']}, 'otel'); })),
            if (b['tur'] == 'aday' && b['aday_id'] == null) Butun(child: Padding(padding: const EdgeInsets.only(top: 10), child: Dugme(c('Yönetici havuzuna al'), simge: 'ekip', renk: bej, yaziRengi: yazi, is_: () { Navigator.pop(p); havuzFormu(b, '/basvurular/${b['id']}/havuz'); }))),
            Butun(child: Padding(padding: const EdgeInsets.only(top: 10), child: Dugme(c('Başvuruyu sil'), renk: pembe, yaziRengi: kirmizi, simge: 'cop', is_: () { Navigator.pop(p); eminMi(c('Başvuruyu sil'), c('{ad} adlı kişinin başvurusu ve CV\'si kalıcı olarak silinir.', {'ad': b['ad']}), () async { await sunucu.gonder('/basvurular/${b['id']}/sil'); yenileHepsi(); }, c('Kalıcı olarak sil')); }))),
          ])),
        ])));
  }

  @override
  Widget build(BuildContext context) => SonsuzListe<J>(
        anahtar: 'basvurular$_d$_t', baslik: c('Başvurular'), bos: c('Burada başvuru yok.'), getir: (sonra) => sunucu.al('/basvurular', {'durum': _d, 'tur': _t, 'sonra': sonra}),
        ustCiz: (ilk) { final s = ilk?['sayilar'] as J? ?? {}; return [Bolmeli(secenek: {for (final e in _durum.entries) e.key: '${c(e.value)} ${s[e.key] ?? 0}'}, secili: _d, sec: (k) => setState(() => _d = k)), const SizedBox(height: 12), Haplar(secenek: {'': c('Hepsi'), for (final e in _tur.entries) e.key: c(e.value)}, secili: _t, sec: (k) => setState(() => _t = k)), const SizedBox(height: 8)]; },
        satir: (b) => Kaydir(key: ValueKey(b['id']), eylemler: [('telefon', c('Ara'), orta, () => ara(b['telefon'])), if (b['durum'] != 'bakildi') ('tik', c('Bakıldı'), yesil, () => _tasi(b, 'bakildi')), if (b['durum'] != 'arsiv') ('arsiv', c('Arşivle'), gece, () => _tasi(b, 'arsiv'))],
            child: Satir(bas: Yuz(b['ad'], simge: b['tur'] == 'isveren' ? 'firmalar' : null), baslik: b['ad'], alt: '${c(_tur[b['tur']]!)}\n${b['mesaj']}', altSatir: 2, sag: Text(zaman(b['tarih']), style: tip(13, FontWeight.w400, yaziAcik)), basinca: () => _ac(b))),
      );
}
