// by-code yuEZ
import 'dart:async';
import 'package:flutter/material.dart';
import '../arac.dart';
import '../oturum.dart';
import '../parca/alan.dart';
import '../parca/butun.dart';
import '../parca/damla.dart';
import '../parca/parca.dart';
import '../parca/sayfa.dart';
import '../sunucu.dart';
import '../tema.dart';
import 'kabuk.dart';
import 'ortak.dart';

final adaySuzgeci = ValueNotifier<String>('');

class Adaylar extends StatefulWidget {
  const Adaylar({super.key});
  @override
  State<Adaylar> createState() => _AdaylarState();
}

class _AdaylarState extends State<Adaylar> {
  String _ara = '';
  @override
  void initState() { super.initState(); adaySuzgeci.addListener(_ciz); }
  @override
  void dispose() { adaySuzgeci.removeListener(_ciz); super.dispose(); }
  void _ciz() => setState(() {});
  @override
  Widget build(BuildContext context) {
    final s = adaySuzgeci.value, otel = oturum.rol == 'otel', kisa = MediaQuery.sizeOf(context).height < 700; // kısa telefonda ilk kart da sığsın
    return SonsuzListe<J>(
      anahtar: 'adaylar$s|$_ara', baslik: '[[${c('Adaylar')}]]', sol: benim(), sag: zil(), bos: c('Bu aramaya uyan aday yok.'), dipte: dipPayi,
      getir: (sonra) async {
        final q = {'ara': _ara, if (s == 'isler') 'isler': 1 else 'asama': s, if (otel) 'grup': 1, 'sonra': sonra};
        if (sonra != null) return await sunucu.al('/adaylar', q);
        final r = await Future.wait([sunucu.al('/adaylar', q), sunucu.al('/adaylar/sayilar'), if (otel) sunucu.al('/talepler')]);
        return {...r[0], 'sayilar': r[1], if (otel) 'talepler': {for (final t in r[2]['liste']) t['id']: t}};
      },
      ust: [AraKutusu(c('Ad, e-posta veya pozisyon'), (v) => setState(() => _ara = v)), const SizedBox(height: 12)],
      ustCiz: (ilk) => [Haplar(secili: s, sec: (k) => adaySuzgeci.value = k, secenek: _haplar(ilk?['sayilar'], s, otel)), const SizedBox(height: 14)],
      bolum: otel ? (ilk, once, a) => _talepBasi(kisa, ilk, once, a) : null, satir: AdayKarti.new,
    );
  }
}

// Yalnız adayı olan adımlar, yanında kaç kişi olduğuyla
Map<String, String> _haplar(J? say, String secili, bool otel) {
  final asama = (say?['asama'] ?? const {}) as Map, isler = say?['isler'] ?? 0;
  return {
    '': c('Tümü'),
    if (secili == 'isler' || isler > 0 && !(otel && isler == asama['otel'])) 'isler': '${c('İşlem bekleyenler')} $isler',
    for (final a in oturum.asamalar) if (secili == a[0] || (asama[a[0]] ?? 0) > 0) a[0]: '${otel && a[0] == 'otel' ? c('Onayınızı bekleyen') : c(asamaKisa[a[0]]!)} ${asama[a[0]] ?? 0}',
  };
}
// Otelde adaylar sunuldukları talebin altında durur
Widget? _talepBasi(bool kisa, J? ilk, J? once, J a) {
  final t = once?['talep_id'] == a['talep_id'] ? null : ilk?['talepler']?[a['talep_id']];
  return t == null ? null : Butun(pay: 66, child: Padding(padding: EdgeInsets.fromLTRB(kenar, once == null ? 0 : 12, kenar, kisa ? 6 : 10), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Semantics(header: true, child: Text(c('{p} talebiniz', {'p': c(t['pozisyon'])}), style: tip(18.5, w7))), if (!kisa) Text(c('{a} kişiden {n} kişi tamam', {'a': t['adet'], 'n': t['onayli']}), style: tip(14, FontWeight.w400, yaziAcik)),
      ])));
}

class AraKutusu extends StatefulWidget {
  const AraKutusu(this.ipucu, this.ara, {super.key});
  final String ipucu;
  final ValueChanged<String> ara;
  @override
  State<AraKutusu> createState() => _AraKutusuState();
}

class _AraKutusuState extends State<AraKutusu> {
  final _k = TextEditingController();
  Timer? _bekle;
  @override
  void dispose() { _bekle?.cancel(); _k.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(horizontal: kenar), child: Giris(etiket: widget.ipucu, kalem: _k, simge: 'ara', eylem: TextInputAction.search, degisti: (v) { _bekle?.cancel(); _bekle = Timer(const Duration(milliseconds: 260), () => widget.ara(v.trim())); }));
}

// Kaydırdıkça devamı gelen liste. Süzgeç değişince eski liste yenisi gelene kadar yerinde durur.
class SonsuzListe<T> extends StatefulWidget {
  const SonsuzListe({super.key, required this.anahtar, required this.baslik, required this.getir, required this.satir, required this.bos, this.ust = const [], this.ustCiz, this.bolum, this.sol, this.sag, this.dipte = 40, this.alan = 'liste', this.tasma = 0, this.simge});
  final String anahtar, baslik, bos, alan;
  final Future<J> Function(Object? sonra) getir;
  final Widget Function(T) satir;
  final Widget? Function(J? ilk, T? once, T bu)? bolum; // satırın üstüne gelen başlık
  final List<Widget> ust;
  final List<Widget> Function(J? ilk)? ustCiz;
  final Widget? sol, sag;
  final double dipte, tasma;
  final String? simge; // liste boşken görünen
  @override
  State<SonsuzListe<T>> createState() => _SonsuzState<T>();
}

class _SonsuzState<T> extends State<SonsuzListe<T>> {
  final _kay = ScrollController();
  List<T>? _l;
  J? _ilk;
  Object? _sonra;
  String? _hata;
  bool _mesgul = false;
  int _no = 0;
  @override
  void initState() { super.initState(); _kay.addListener(_dip); _koy(onbellek[widget.anahtar]); _al(); yenileyici.addListener(_tazele); }
  @override
  void didUpdateWidget(SonsuzListe<T> o) { super.didUpdateWidget(o); if (o.anahtar != widget.anahtar) { _koy(onbellek[widget.anahtar]); if (_kay.hasClients && _kay.offset > 130) _kay.jumpTo(0); _al(); } }
  @override
  void dispose() { yenileyici.removeListener(_tazele); _kay.dispose(); super.dispose(); }
  void _koy(J? v) { if (v == null) return; _ilk = v; _l = (v[widget.alan] as List).cast<T>(); _sonra = v['sonra']; _hata = null; }
  void _tazele() => _al(_l?.length ?? 0);
  // Arka planda tazelenirken inilen yere kadar olan sayfaların hepsi alınır, kişi kaldığı satırda kalır
  Future<void> _al([int enAz = 0]) async {
    final bu = ++_no, a = widget.anahtar;
    try {
      final v = await widget.getir(null), l = [...(v[widget.alan] as List).cast<T>()];
      onbellek[a] = v;
      var sonra = v['sonra'];
      while (sonra != null && l.length < enAz && mounted && bu == _no) { final d = await widget.getir(sonra); l.addAll((d[widget.alan] as List).cast<T>()); sonra = d['sonra']; }
      if (mounted && bu == _no) setState(() { _koy(v); _l = l; _sonra = sonra; });
    }
    on Hata catch (e) { if (mounted && bu == _no) { if (_l == null) { setState(() => _hata = e.mesaj); } else { haber(e.mesaj, kotu: true); } } }
  }
  Future<void> _dip() async {
    if (_mesgul || _sonra == null || _kay.position.extentAfter > 600) return;
    _mesgul = true;
    final bu = _no;
    try { final v = await widget.getir(_sonra); if (mounted && bu == _no) setState(() { _l = [..._l!, ...(v[widget.alan] as List).cast<T>()]; _sonra = v['sonra']; }); } on Hata catch (e) { haber(e.mesaj, kotu: true); }
    _mesgul = false;
  }
  Widget _satir(int i) {
    final s = widget.satir(_l![i]), b = widget.bolum?.call(_ilk, i == 0 ? null : _l![i - 1], _l![i]);
    return b == null ? s : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [b, s]);
  }
  @override
  Widget build(BuildContext context) => Sayfa(baslik: widget.baslik, sol: widget.sol, sag: widget.sag, tasma: widget.tasma, dipte: widget.dipte, yenile: _al, kaydirici: _kay, icerik: [
        kutu(Column(children: [...widget.ust, ...?widget.ustCiz?.call(_ilk)])),
        if (_l == null) kutu(_hata == null ? const Iskelet() : Bos(_hata!, simge: 'ret'))
        else if (_l!.isEmpty) kutu(widget.simge == null ? Bos(widget.bos) : Bos(widget.bos, simge: widget.simge!))
        else SliverList.builder(itemCount: _l!.length + 1, itemBuilder: (_, i) => i < _l!.length ? _satir(i) : _sonra == null ? const SizedBox() : const Padding(padding: EdgeInsets.all(20), child: Center(child: Damla()))),
      ]);
}
