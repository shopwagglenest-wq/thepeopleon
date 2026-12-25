// by-code yuEZ
// Konuşma ekranı. Görüşme daveti konuşmanın içinde kart olarak durur, karşı taraf oradan yanıtlar.
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../arac.dart';
import '../oturum.dart';
import '../parca/kabartma.dart';
import '../parca/alan.dart';
import '../parca/dalga.dart';
import '../parca/ikon.dart';
import '../parca/parca.dart';
import '../parca/sayfa.dart';
import '../sunucu.dart';
import '../tema.dart';
import '../veri/adlar.dart';
import 'aday.dart';

class Sohbet extends StatefulWidget {
  const Sohbet(this.id, {super.key, required this.baslik, this.alt = ''});
  final int id;
  final String baslik, alt;
  @override
  State<Sohbet> createState() => _SohbetState();
}

class _SohbetState extends State<Sohbet> {
  final _yaz = TextEditingController();
  List<J>? _l;
  J? _s;
  bool _eski = false, _gidiyor = false, _aliniyor = false;
  Timer? _dongu;
  @override
  void initState() { super.initState(); _hepsi(); _dongu = Timer.periodic(const Duration(seconds: 4), (_) { if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.paused) _yeniler(); }); }
  @override
  void dispose() { _dongu?.cancel(); _yaz.dispose(); super.dispose(); }

  Future<void> _hepsi() => dene(() async { final d = await sunucu.al('/mesajlar/${widget.id}'); if (mounted) setState(() { _s = d['sohbet']; _l = (d['liste'] as List).cast<J>(); _eski = d['eski'] == true; }); oturum.say(); });
  Future<void> _yeniler() async {
    if (_l == null || _aliniyor) return;
    _aliniyor = true;
    try {
      final bekleyen = _l!.any((m) => m['gorusme'] != null && m['yanit'] == null);
      final d = await sunucu.al('/mesajlar/${widget.id}', {if (!bekleyen) 'sonra': _l!.isEmpty ? 0 : _l!.last['id']}), l = (d['liste'] as List).cast<J>();
      if (!mounted || l.isEmpty) return;
      // Yanıt bekleyen davet varsa son sayfa baştan alınır, kabul hemen görünür
      setState(() => _l = bekleyen ? [..._l!.where((m) => m['id'] < l.first['id']), ...l] : [..._l!, ...l]);
    } on Hata catch (_) { /* sonraki turda yeniden denenir */ } finally { _aliniyor = false; }
  }
  Future<void> _eskiler() => dene(() async { final d = await sunucu.al('/mesajlar/${widget.id}', {'once': _l!.first['id']}); if (mounted) setState(() { _l = [...(d['liste'] as List).cast<J>(), ..._l!]; _eski = d['eski'] == true; }); });
  Future<void> _gonder() async {
    final m = _yaz.text.trim();
    if (m.isEmpty || _gidiyor) return;
    setState(() => _gidiyor = true);
    if (await dene(() => sunucu.gonder('/mesajlar/${widget.id}', {'metin': m}))) { _yaz.clear(); titre(); await _yeniler(); }
    if (mounted) setState(() => _gidiyor = false);
  }
  Future<void> _planla() async { if (await gorusmePlanla(widget.id, widget.baslik, _s?['foto'])) await _yeniler(); }
  void _yanit(J m, bool kabul) => dene(() async { await sunucu.gonder('/mesajlar/${widget.id}/gorusme/${m['id']}', {'kabul': kabul}); await _hepsi(); });

  @override
  Widget build(BuildContext context) {
    final pay = MediaQuery.paddingOf(context), klavye = MediaQuery.viewInsetsOf(context).bottom, cubuk = pay.top + 82, l = _l ?? const <J>[], acikMi = _s?['acik'] != false, planlar = oturum.rol != 'personel';
    return AnnotatedRegion<SystemUiOverlayStyle>(value: SystemUiOverlayStyle.light, child: Scaffold(resizeToAvoidBottomInset: false, body: Stack(children: [
      Positioned.fill(child: Padding(padding: EdgeInsets.only(bottom: klavye), child: Column(children: [
        Expanded(child: _l == null ? Padding(padding: EdgeInsets.only(top: cubuk), child: const Iskelet()) : ListView.builder(
          reverse: true, padding: EdgeInsets.fromLTRB(16, cubuk + 16, 16, 10), keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag, itemCount: l.length + 1,
          itemBuilder: (_, i) {
            if (i == l.length) return _eski ? Padding(padding: const EdgeInsets.only(bottom: 14), child: Center(child: Dokun(basinca: _eskiler, child: Padding(padding: const EdgeInsets.all(10), child: Text(c('Eski mesajlar'), style: tip(14.5, w6, yesil)))))) : const SizedBox();
            final y = l.length - 1 - i, m = l[y], t = tarih(m['tarih'])!, once = y > 0 ? tarih(l[y - 1]['tarih']) : null;
            return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (once == null || !ayniGun(once, t)) Padding(padding: const EdgeInsets.symmetric(vertical: 14), child: Center(child: Text(ayniGun(t, DateTime.now()) ? c('Bugün') : gun(t), style: tip(13, w6, yaziAcik)))),
              _Balon(m, key: ValueKey(m['id']), adGoster: m['benim'] != true && (y == 0 || l[y - 1]['ad'] != m['ad'] || l[y - 1]['benim'] == true) && _s?['kanal'] == 'personel', yanit: (k) => _yanit(m, k)),
            ]);
          },
        )),
        Padding(padding: EdgeInsets.fromLTRB(14, 6, 14, (klavye > 0 ? 0 : pay.bottom) + 12), child: !acikMi ? Text(c('Bu aday artık bu otelde değil. Konuşma yalnızca okunabilir.'), textAlign: TextAlign.center, style: tip(14, FontWeight.w400, yaziAcik)) : Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          if (planlar) Padding(padding: const EdgeInsets.only(right: 9), child: Yuvarlak('arti', etiket: c('Görüşme planla'), zemin: Colors.white, renk: koyuYesil, boy: 54, basinca: _planla)),
          Expanded(child: Container(constraints: const BoxConstraints(minHeight: 54), alignment: Alignment.center, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(27)), child: TextField(controller: _yaz, minLines: 1, maxLines: 5, maxLength: 2000, textCapitalization: TextCapitalization.sentences, style: tip(16.5), decoration: InputDecoration(hintText: c('Mesaj yaz'), hintMaxLines: 1, hintStyle: tip(16.5, FontWeight.w400, yaziAcik), counterText: '', border: InputBorder.none, isDense: true, contentPadding: const EdgeInsets.symmetric(horizontal: 21, vertical: 15))))),
          const SizedBox(width: 9),
          AnimatedOpacity(opacity: _gidiyor ? .5 : 1, duration: const Duration(milliseconds: 150), child: Yuvarlak('gonder', etiket: c('Gönder'), zemin: yesil, boy: 54, basinca: _gonder)),
        ])),
      ]))),
      Positioned(top: 0, left: 0, right: 0, height: cubuk, child: CustomPaint(painter: _Ust(), child: Padding(padding: EdgeInsets.fromLTRB(10, pay.top + 10, 16, 0), child: Align(alignment: Alignment.topCenter, child: Row(children: [
        Yuvarlak('geri', etiket: c('Geri'), zemin: Colors.transparent, boy: 44, basinca: () => Navigator.maybePop(context)),
        Expanded(child: Dokun(basinca: _s == null || oturum.rol == 'personel' ? null : () => git(AdayEkrani(_s!['aday_id'], _s!)), child: Row(children: [oturum.rol == 'personel' ? const Yuz('', biz: true, boy: 46) : Yuz(widget.baslik, foto: _s?['foto'], boy: 46), const SizedBox(width: 12), Expanded(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [Text(widget.baslik, maxLines: 1, overflow: TextOverflow.ellipsis, style: tip(17, w7, Colors.white)), if (widget.alt.isNotEmpty) Text(widget.alt, maxLines: 1, overflow: TextOverflow.ellipsis, style: tip(13.5, FontWeight.w400, const Color(0xFFC9D3CB)))]))]))),
      ]))))),
    ])));
  }
}

class _Ust extends CustomPainter {
  _Ust() : super(repaint: DalgaSaati.an);
  @override
  void paint(Canvas t, Size s) {
    t..save()..clipPath(koyuAlan(s, s.height, 0, kose: -28))..drawRect(Offset.zero & s, Paint()..color = gece);
    koseDalgasi(t, s, DalgaSaati.an.value, boy: 146, sonuk: true);
    t.restore();
  }
  @override
  bool shouldRepaint(_Ust o) => false;
}

class _Balon extends StatelessWidget {
  const _Balon(this.m, {super.key, required this.adGoster, required this.yanit});
  final J m;
  final bool adGoster;
  final ValueChanged<bool> yanit;
  @override
  Widget build(BuildContext context) {
    final benim = m['benim'] == true, g = tarih(m['gorusme']), kose = BorderRadius.only(topLeft: const Radius.circular(24), topRight: const Radius.circular(24), bottomLeft: Radius.circular(benim ? 24 : 6), bottomRight: Radius.circular(benim ? 6 : 24)), y = m['yanit'];
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: DateTime.now().difference(tarih(m['tarih'])!).inSeconds < 8 ? 0 : 1, end: 1), duration: const Duration(milliseconds: 300), curve: egri,
      builder: (_, t, w) => Opacity(opacity: t, child: Transform.scale(scale: .9 + .1 * t, alignment: benim ? Alignment.bottomRight : Alignment.bottomLeft, child: w)),
      child: Align(alignment: benim ? Alignment.centerRight : Alignment.centerLeft, child: Padding(padding: const EdgeInsets.only(bottom: 9), child: Column(crossAxisAlignment: benim ? CrossAxisAlignment.end : CrossAxisAlignment.start, children: [
        if (adGoster) Padding(padding: const EdgeInsets.only(left: 6, bottom: 4), child: Text('${m['ad'] ?? c('Silinen hesap')}${m['rol'] == 'admin' ? ', The PeopleOn' : m['firma'] != null ? ', ${m['firma']}' : ''}', style: tip(12.5, w6, yaziAcik))),
        ConstrainedBox(constraints: BoxConstraints(maxWidth: min(MediaQuery.sizeOf(context).width * (g == null ? .74 : .78), 420)), child: g == null
            ? Container(padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 12), decoration: BoxDecoration(color: benim ? yesil : Colors.white, borderRadius: kose), child: Text('${m['metin']}', style: tip(16, FontWeight.w400, benim ? Colors.white : yazi, 1.4)))
            : Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: kose, boxShadow: golge), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(children: [Container(width: 46, height: 46, alignment: Alignment.center, decoration: const Kabartma.nane(), child: const Ikon('takvim', boy: 22, renk: koyuYesil)), const SizedBox(width: 13), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(c('Görüntülü görüşme'), style: tip(16, w6)), Text('${uzunGun(g)}, ${saat(g)}', style: tip(14, FontWeight.w400, yaziAcik))]))]),
                const SizedBox(height: 14),
                if (y != null) Container(height: 44, alignment: Alignment.center, decoration: BoxDecoration(color: y == 'kabul' ? buz : pembe, borderRadius: BorderRadius.circular(22)), child: Row(mainAxisSize: MainAxisSize.min, children: [Ikon(y == 'kabul' ? 'tik' : 'kapat', boy: 17, renk: y == 'kabul' ? koyuYesil : kirmizi), const SizedBox(width: 9), Text(y == 'kabul' ? c('Kabul edildi') : c('Başka saat istendi'), style: tip(14.5, w6, y == 'kabul' ? koyuYesil : kirmizi))]))
                else if (benim) Container(height: 44, alignment: Alignment.center, decoration: BoxDecoration(color: sari, borderRadius: BorderRadius.circular(22)), child: Text(c('Yanıt bekleniyor'), style: tip(14.5, w6, sariKoyu)))
                else Row(children: [Expanded(child: Dugme(c('Kabul et'), boy: 46, is_: () => yanit(true))), const SizedBox(width: 8), Expanded(child: Dugme(c('Uygun değil'), boy: 46, renk: bej, yaziRengi: yazi, is_: () => yanit(false)))]),
              ]))),
        Padding(padding: const EdgeInsets.fromLTRB(6, 4, 6, 0), child: Text(saat(m['tarih']), style: tip(11.5, FontWeight.w400, yaziAcik))),
      ]))),
    );
  }
}

// Gün ve saat seçtiren pencere
Future<bool> gorusmePlanla(int sohbet, String kisi, [String? foto]) async => await pencere<bool>((b) => _Plan(sohbet, kisi, foto)) ?? false;
class _Plan extends StatefulWidget {
  const _Plan(this.sohbet, this.kisi, this.foto);
  final String? foto;
  final int sohbet;
  final String kisi;
  @override
  State<_Plan> createState() => _PlanState();
}

class _PlanState extends State<_Plan> {
  static const _saatler = ['09:00', '10:00', '11:30', '13:00', '14:00', '15:30', '17:00', '18:30'];
  late DateTime _gun = _gunler.first;
  String _saat = '14:00', _uyari = '';
  bool _ozel = false;
  List<DateTime> get _gunler { final b = DateTime.now(); return [for (var i = 1; i <= 21; i++) DateTime(b.year, b.month, b.day + i)]; }
  Future<void> _gonder() async {
    setState(() => _uyari = '');
    try { await sunucu.gonder('/mesajlar/${widget.sohbet}/gorusme', {'zaman': '${iso(_gun)}T$_saat'}); if (mounted) Navigator.pop(context, true); haber(c('Davet gönderildi')); } on Hata catch (e) { if (mounted) setState(() => _uyari = e.mesaj); }
  }
  @override
  Widget build(BuildContext context) {
    final gunler = _gunler, w = (MediaQuery.sizeOf(context).width - 2 * kenar - 48) / 5;
    return SingleChildScrollView(padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + 18), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      PencereBasi(c('Görüşme planla'), alt: widget.kisi, kisi: Yuz(widget.kisi, foto: widget.foto, boy: 52)),
      Padding(padding: const EdgeInsets.fromLTRB(kenar, 4, kenar, 12), child: Text('${ayYalinAd[dil]![_gun.month - 1]} ${_gun.year}', style: tip(16, w6))),
      SizedBox(height: 84, child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: kenar), children: [for (final g in gunler) Padding(padding: const EdgeInsets.only(right: 12), child: Dokun(secili: g == _gun, etiket: uzunGun(g), basinca: () { titre(); setState(() => _gun = g); }, child: AnimatedContainer(
        duration: const Duration(milliseconds: 220), width: w, decoration: BoxDecoration(color: g == _gun ? yesil : Colors.white, borderRadius: BorderRadius.circular(24)),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text(gunAd[dil]![g.weekday - 1], style: tip(13.5, w6, g == _gun ? Colors.white : yazi)), const SizedBox(height: 4), Text('${g.day}', style: tip(22, w7, g == _gun ? Colors.white : yazi, 1.1))]),
      )))])),
      Padding(padding: const EdgeInsets.fromLTRB(kenar, 24, kenar, 12), child: Text(c('Saat'), style: tip(16, w6))),
      Padding(padding: const EdgeInsets.symmetric(horizontal: kenar), child: LayoutBuilder(builder: (context, k) => Wrap(spacing: 10, runSpacing: 10, children: [
        for (final s in [..._saatler, '']) () {
          final secili = s.isEmpty ? _ozel : !_ozel && s == _saat;
          return SizedBox(width: (k.maxWidth - 20) / 3, child: Dokun(secili: secili, basinca: () async { titre(); if (s.isNotEmpty) { setState(() { _ozel = false; _saat = s; }); return; } final o = await saatSor(c('Saat')); if (o != null && mounted) setState(() { _ozel = true; _saat = o; }); }, child: AnimatedContainer(
            duration: const Duration(milliseconds: 220), height: 50, alignment: Alignment.center, decoration: BoxDecoration(color: secili ? gece : Colors.white, borderRadius: BorderRadius.circular(25)), child: Text(s.isEmpty ? (_ozel ? _saat : c('Başka')) : s, style: tip(15.5, w6, secili ? Colors.white : yazi)),
          )));
        }(),
      ]))),
      Padding(padding: const EdgeInsets.fromLTRB(kenar + 2, 14, kenar, 0), child: Text(c('Saatler Türkiye saatine göredir.'), style: tip(13.5, FontWeight.w400, yaziAcik))),
      Padding(padding: const EdgeInsets.fromLTRB(kenar, 18, kenar, 0), child: Column(children: [Uyari(_uyari.isEmpty ? null : _uyari), Dugme(c('{gun} {saat} için davet et', {'gun': gunUzunAd[dil]![_gun.weekday - 1], 'saat': _saat}), is_: _gonder)])),
    ]));
  }
}
