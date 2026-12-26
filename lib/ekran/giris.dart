// by-code yuEZ
// Açılış, giriş, üyelik ve şifre tek ekrandır. Bölüm değişince sayfa yenilenmez: dalgalar yeni biçimine akar, alanlar yerinde açılıp kapanır.
import 'dart:async';
import 'dart:io' show Platform;
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../arac.dart';
import '../oturum.dart';
import '../parca/alan.dart';
import '../parca/dalga.dart';
import '../parca/firca.dart';
import '../parca/ikon.dart';
import '../parca/kabartma.dart';
import '../parca/logo.dart';
import '../parca/parca.dart';
import '../sosyal.dart';
import '../sunucu.dart';
import '../tema.dart';
import 'tanitim.dart';

class _Bolum {
  const _Bolum(this.uye, this.ust, this.baslik, this.alt, this.dugme, this.alan);
  final bool uye; // yeşil başlık, yuvarlak köşeli açık sayfa
  final double ust; // başlığın boyu, durum çubuğu hariç
  final String baslik, alt, dugme;
  final Set<String> alan;
}
const _bolum = {
  'giris': _Bolum(false, 252, 'Doğru insan, [[doğru işletme]]', 'Giriş yapın, sürecinizi adım adım takip edin.', 'Giriş yap', {'eposta', 'sifre', 'unuttum', 'sosyal', 'uye'}),
  'uyelik': _Bolum(true, 204, 'Yeni bir [[başlangıç]]', 'Hesabınızı bir dakikada oluşturun.', 'Hesap oluştur', {'ad', 'eposta', 'kvkk', 'sosyal', 'donus'}),
  'katil': _Bolum(true, 204, 'Yeni bir [[başlangıç]]', '', 'Hesap oluştur', {'ad', 'kvkk', 'donus'}), // Google ya da LinkedIn ile ilk gelen
  'sifre': _Bolum(false, 272, 'Şifrenizi [[yenileyelim]]', 'E-postanızı yazın, size bağlantı gönderelim.', 'Bağlantı gönder', {'bosluk', 'eposta', 'donus'}),
  'kod': _Bolum(false, 272, 'Güvenlik [[kodunuz]]', 'Telefonunuzdaki 6 haneli kod', 'Giriş yap', {'bosluk', 'kod', 'donus'}),
  'belirle': _Bolum(true, 204, 'Şifrenizi [[belirleyin]]', 'En az 10 karakter kullanın.', 'Şifreyi kaydet', {'sifre'}),
  'posta': _Bolum(false, 272, 'E-postanızı [[kontrol edin]]', '', 'E-postamı aç', {'mesaj', 'tekrar', 'donus'}),
};
const kvkkYolu = {'tr': '/kvkk', 'en': '/en/privacy', 'ru': '/ru/konfidentsialnost', 'de': '/de/datenschutz', 'pl': '/pl/prywatnosc'};

class GirisEkrani extends StatefulWidget {
  const GirisEkrani({super.key, required this.acilis, required this.tamam});
  final bool acilis;
  final VoidCallback tamam;
  @override
  State<GirisEkrani> createState() => _GirisState();
}

class _GirisState extends State<GirisEkrani> with TickerProviderStateMixin {
  late final _logo = AnimationController(vsync: this, duration: const Duration(milliseconds: logoSuresi), value: widget.acilis ? 0 : 1);
  late final _gel = AnimationController(vsync: this, duration: const Duration(milliseconds: 1250), value: widget.acilis ? 0 : 1);
  late final _gec = AnimationController(vsync: this, duration: const Duration(milliseconds: 640), value: 1);
  late final _kapla = AnimationController(vsync: this, duration: const Duration(milliseconds: 520));
  late final _titre = AnimationController(vsync: this, duration: const Duration(milliseconds: 380));
  final _k = {for (final a in ['ad', 'eposta', 'sifre', 'kod']) a: TextEditingController()};
  final _kay = ScrollController(), _dugme = GlobalKey<DugmeState>();
  String _ad = 'giris', _once = 'giris', _davet = '';
  String? _uyari;
  Map<String, String> _hata = const {};
  bool _tanitim = false, _kvkk = false, _uyelikten = false;
  J? _bilet; // Google ya da LinkedIn dönüşü
  String _biletEposta = '';
  Timer? _sayac;
  int _kalan = 0;

  @override
  void initState() {
    super.initState();
    _k['eposta']!.text = oturum.kisi?['eposta'] ?? '';
    if (widget.acilis) _ac();
  }
  Future<void> _ac() async {
    final hazir = oturum.basla();
    await _logo.animateTo(.9);
    _logo.forward();
    await hazir;
    if (!mounted) return;
    if (oturum.ben != null) { await _bitir(); return; }
    setState(() { _k['eposta']!.text = oturum.kisi?['eposta'] ?? ''; _tanitim = !oturum.tanitildi; });
    if (!_tanitim) _gel.forward();
  }
  void _tanitildi() { oturum.tanit(); setState(() => _tanitim = false); _gel.forward(); }
  Future<void> _bitir() async {
    TextInput.finishAutofillContext();
    await _kapla.forward();
    if (mounted) widget.tamam();
  }
  @override
  void dispose() { _sayac?.cancel(); for (final x in [_logo, _gel, _gec, _kapla, _titre]) { x.dispose(); } for (final x in _k.values) { x.dispose(); } _kay.dispose(); super.dispose(); }

  void _git(String ad) {
    if (ad == _ad || _gec.isAnimating) return;
    FocusScope.of(context).unfocus();
    if (ad != 'kod' && ad != 'katil') _bilet = null;
    if (ad == 'belirle' || _ad == 'belirle') _k['sifre']!.clear();
    if (_kay.hasClients && _kay.offset > 0) _kay.animateTo(0, duration: const Duration(milliseconds: 300), curve: egri);
    setState(() { _once = _ad; _ad = ad; _uyari = null; _hata = const {}; });
    _gec.forward(from: 0);
  }

  String _v(String k) => k == 'sifre' ? _k[k]!.text : k == 'eposta' ? _k[k]!.text.replaceAll(RegExp(r'[\s\u200b]'), '') : _k[k]!.text.trim();
  // Eksik ya da yanlış alanın uyarısı kendi altında çıkar
  Map<String, String> _eksik() {
    final a = _bolum[_ad]!.alan;
    return {
      if (a.contains('ad') && _v('ad').length < 2) 'ad': c('Adınızı ve soyadınızı yazın'),
      if (a.contains('eposta') && _v('eposta').isEmpty) 'eposta': c('E-posta adresinizi yazın') else if (a.contains('eposta') && !epostaMi.hasMatch(_v('eposta'))) 'eposta': c('Geçerli bir e-posta adresi yazın.'),
      if (a.contains('sifre') && _v('sifre').isEmpty) 'sifre': c('Şifrenizi yazın') else if (_ad == 'belirle' && _v('sifre').length < 10) 'sifre': c('Şifre en az 10 karakter olmalı.'),
      if (a.contains('kod') && _v('kod').length < 6) 'kod': c('6 haneli kodu yazın'),
      if (a.contains('kvkk') && !_kvkk) 'kvkk': c('Devam etmek için onay vermeniz gerekiyor.'),
    };
  }
  void _yazildi(String k) { if (_hata.containsKey(k)) setState(() => _hata = {..._hata}..remove(k)); }

  Future<void> _gonder() async {
    FocusScope.of(context).unfocus();
    final e = _eksik();
    setState(() { _uyari = null; _hata = e; });
    if (e.isNotEmpty) { _titre.forward(from: 0); return; }
    try {
      switch (_ad) {
        case 'katil': await _hesapla({'ad': _v('ad'), 'kvkk': 'on'});
        case 'kod' when _bilet != null: await _hesapla({'kod': _v('kod')});
        case 'giris' || 'kod':
          final r = await sunucu.gonder('/giris', {'eposta': _v('eposta'), 'sifre': _v('sifre'), if (_ad == 'kod') 'kod': _v('kod')});
          if (r['kod'] == true) { _git('kod'); return; }
          await oturum.kimim();
          await _bitir();
        case 'uyelik':
          _uyelikten = true;
          final yol = await _iste();
          if (yol != null) { _davet = yol.split('#').last; _git('belirle'); } else { _git('posta'); }
        case 'belirle':
          final r = await sunucu.gonder('/davet', {'davet': _davet, 'sifre': _v('sifre')});
          if (r['giris'] == true) { _git('giris'); return; }
          await oturum.kimim();
          await _bitir();
        default:
          _uyelikten = false;
          await _iste();
          _git('posta');
      }
    } on Hata catch (e) {
      if (!mounted) return;
      setState(() => _uyari = e.mesaj);
      _titre.forward(from: 0);
    }
  }
  Future<void> _sosyal(String ad) async {
    FocusScope.of(context).unfocus();
    setState(() { _uyari = null; _hata = const {}; });
    try {
      final b = await Sosyal.ac(ad);
      if (b == null || !mounted) return;
      _bilet = b;
      await _hesapla(const {});
    } on Hata catch (e) { haber(e.mesaj, kotu: e.kod != 1); }
  }
  // Hesabı olan girer. İki adımlı giriş açıksa kod, ilk kez geliyorsa onay istenir.
  Future<void> _hesapla(J ek) async {
    final r = await sunucu.gonder('/sosyal/bitir', {...?_bilet, ...ek});
    if (!mounted) return;
    if (r['kod'] == true) { _git('kod'); return; }
    if (r['kvkk'] == true) { _k['ad']!.text = '${r['ad'] ?? ''}'; _biletEposta = '${r['eposta'] ?? ''}'; _git('katil'); return; }
    await oturum.kimim();
    await _bitir();
  }
  // Bağlantı isteği. Yeniden istemek için bir dakika beklenir.
  Future<String?> _iste() async {
    final r = _uyelikten ? await sunucu.gonder('/uyelik', {'ad': _v('ad'), 'eposta': _v('eposta'), 'kvkk': 'on'}) : await sunucu.gonder('/sifre-iste', {'eposta': _v('eposta')});
    _sayac?.cancel();
    _kalan = 60;
    _sayac = Timer.periodic(const Duration(seconds: 1), (t) { if (!mounted || --_kalan <= 0) t.cancel(); if (mounted) setState(() {}); });
    return r['yol'] as String?;
  }
  Future<void> _tekrar() async {
    if (_kalan > 0) return;
    await dene(() async { await _iste(); if (mounted) setState(() {}); }, 'Bağlantı yeniden gönderildi');
  }
  Future<void> _postaAc() async {
    var oldu = false;
    try { oldu = Platform.isIOS ? await launchUrl(Uri.parse('message://')) : await const MethodChannel('peopleon').invokeMethod<bool>('posta') ?? false; } catch (_) { /* uygulama yok */ }
    if (!oldu) haber(c('E-posta uygulaması açılamadı.'), kotu: true);
  }

  Widget _parca(String ad, int sira, Widget w) => _Acilir(acik: _bolum[_ad]!.alan.contains(ad), child: _gelis(sira, w));
  // Açılışta parçalar sırayla yukarı yükselir
  Widget _gelis(int sira, Widget w) => AnimatedBuilder(animation: _gel, builder: (_, cocuk) {
        final t = egri.transform(((_gel.value * 1250 - 430 - sira * 55) / 560).clamp(0.0, 1.0));
        return t >= 1 ? cocuk! : Opacity(opacity: t, child: Transform.translate(offset: Offset(0, 46 * (1 - t)), child: cocuk));
      }, child: w);
  Widget _bag(String metin, VoidCallback f, [Color renk = koyuYesil]) => Dokun(basinca: f, child: Padding(padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 4), child: Text(metin, maxLines: 1, overflow: TextOverflow.ellipsis, style: tip(15, w6, renk))));

  Widget _alan(String ad, String etiket, String simge, {TextInputType tur = TextInputType.text, List<String> dolgu = const [], bool son = false}) => Padding(padding: const EdgeInsets.only(bottom: 11), child: Giris(
        etiket: etiket, kalem: _k[ad]!, simge: simge, sade: true, hata: _hata[ad], gizli: ad == 'sifre', tur: tur, dolgu: dolgu, degisti: (_) => _yazildi(ad),
        eylem: son ? TextInputAction.done : TextInputAction.next, bitince: son ? () => _dugme.currentState?.calis() : null,
      ));

  @override
  Widget build(BuildContext context) {
    final g = MediaQuery.sizeOf(context), pay = MediaQuery.paddingOf(context), klavye = MediaQuery.viewInsetsOf(context).bottom, b = _bolum[_ad]!, o = _bolum[_once]!, tanidik = _ad == 'giris' && oturum.kisi != null;
    final baslik = tanidik ? c('Merhaba {ad}', {'ad': '[[${'${oturum.kisi!['ad']}'.split(' ').first}]]'}) : c(b.baslik);
    final alt = tanidik ? c('Kaldığınız yerden devam edin.') : _ad == 'posta' ? (_uyelikten ? c('Şifrenizi belirleyeceğiniz bağlantıyı gönderdik.') : c('Şifre yenileme bağlantısını gönderdik.')) : _ad == 'katil' ? _biletEposta : c(b.alt);
    final kisa = g.height < 700, daralt = kisa ? 38.0 : 0.0, dip = max(klavye, pay.bottom) + 14;
    return PopScope(
      canPop: _ad == 'giris', onPopInvokedWithResult: (oldu, _) { if (!oldu) _git('giris'); },
      child: AnnotatedRegion<SystemUiOverlayStyle>(value: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent, systemNavigationBarColor: Colors.transparent, systemNavigationBarIconBrightness: Brightness.dark), child: Scaffold(
        resizeToAvoidBottomInset: false, backgroundColor: kum,
        body: TweenAnimationBuilder<double>(tween: Tween(end: klavye > 60 ? 1 : 0), duration: const Duration(milliseconds: 280), curve: egri, builder: (context, kl, _) {
          double gecis() => egri.transform(_gec.value);
          double uye() => lerpDouble(o.uye ? 1 : 0, b.uye ? 1 : 0, gecis())!;
          // Üyelikte üst alan zaten kısadır, küçük telefonda az daralır ki başlık geri düğmesine değmesin
          double ust() => pay.top + lerpDouble(lerpDouble(o.ust, b.ust, gecis())! - daralt * (1 - uye() * .6), 152, kl)!;
          return Stack(children: [
            Positioned.fill(child: AnimatedBuilder(animation: Listenable.merge([_gel, _gec, _kapla, _kay, DalgaSaati.an]), builder: (_, _) => CustomPaint(painter: _Zemin(uye(), ust() - (_kay.hasClients ? _kay.offset : 0), _gel.value, egri.transform(_kapla.value), DalgaSaati.an.value)))),
            AnimatedBuilder(animation: Listenable.merge([_gel, _kapla]), builder: (_, cocuk) => IgnorePointer(ignoring: _gel.value < .5 || _kapla.value > 0, child: Opacity(opacity: (1 - _kapla.value * 2.4).clamp(0, 1), child: cocuk)), child: SingleChildScrollView(
              controller: _kay, physics: const ClampingScrollPhysics(), padding: EdgeInsets.fromLTRB(kenar, 0, kenar, dip),
              child: ConstrainedBox(constraints: BoxConstraints(minHeight: max(0, g.height - dip)), child: AutofillGroup(child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  AnimatedBuilder(animation: _gec, builder: (_, cocuk) => Container(height: ust(), padding: EdgeInsets.only(bottom: lerpDouble(lerpDouble(46, 17, uye())!, uye() > .5 ? 14 : 30, kl)!), alignment: Alignment.bottomLeft, child: cocuk), child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 420), switchInCurve: const Interval(.35, 1, curve: egri), switchOutCurve: const Interval(.65, 1),
                    layoutBuilder: (cocuk, eski) => Stack(alignment: Alignment.bottomLeft, children: [...eski, ?cocuk]),
                    transitionBuilder: (w, an) => FadeTransition(opacity: an, child: SlideTransition(position: Tween(begin: const Offset(.12, 0), end: Offset.zero).animate(an), child: w)),
                    child: _gelis(0, Column(key: ValueKey(baslik), mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Firca(baslik, boy: lerpDouble(kisa ? 32 : 37, 24, kl)!),
                      if (alt.isNotEmpty) ClipRect(child: Align(heightFactor: 1 - kl, alignment: Alignment.topLeft, child: Opacity(opacity: 1 - kl, child: Padding(padding: const EdgeInsets.only(top: 9), child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: ConstrainedBox(constraints: BoxConstraints(maxWidth: kisa ? 440 : g.width - 2 * kenar), child: Text(alt, maxLines: 2, overflow: TextOverflow.ellipsis, style: tip(15.5, FontWeight.w400, const Color(0xFFE3EAE4))))))))),
                    ])),
                  )),
                  const SizedBox(height: 19),
                  _parca('bosluk', 1, SizedBox(height: kisa ? 14 : 32)),
                  _parca('mesaj', 1, _Gonderildi(_v('eposta'))),
                  _parca('ad', 1, _alan('ad', c('Ad soyad'), 'kisi', tur: TextInputType.name, dolgu: const [AutofillHints.name])),
                  _parca('eposta', 1, _alan('eposta', c('E-posta'), 'posta', tur: TextInputType.emailAddress, dolgu: const [AutofillHints.username, AutofillHints.email], son: !b.alan.contains('sifre'))),
                  _parca('sifre', 2, _alan('sifre', _ad == 'belirle' ? c('Şifre, en az 10 karakter') : c('Şifre'), 'kilit', dolgu: [_ad == 'belirle' ? AutofillHints.newPassword : AutofillHints.password], son: true)),
                  _parca('kod', 2, _alan('kod', c('6 haneli kod'), 'kalkan', tur: TextInputType.number, dolgu: const [AutofillHints.oneTimeCode], son: true)),
                  _parca('unuttum', 3, Transform.translate(offset: const Offset(0, -3), child: Row(mainAxisAlignment: tanidik ? MainAxisAlignment.spaceBetween : MainAxisAlignment.end, children: [
                    if (tanidik) Flexible(child: _bag(c('Ben değilim'), () { setState(() { _k['eposta']!.clear(); _k['sifre']!.clear(); }); oturum.unut().then((_) { if (mounted) setState(() {}); }); })),
                    Flexible(child: _bag(c('Şifremi unuttum'), () => _git('sifre'))),
                  ]))),
                  _parca('kvkk', 3, Padding(padding: const EdgeInsets.only(bottom: 10), child: Isaret(metin: c('Kişisel verilerimin işe yerleştirme amacıyla işlenmesini onaylıyorum.'), acik: _kvkk, hata: _hata['kvkk'], degis: (v) => setState(() { _kvkk = v; _hata = {..._hata}..remove('kvkk'); }), bag: c('Aydınlatma metni'), baginca: () => launchUrl(Uri.parse('$adres${kvkkYolu[dil]}'), mode: LaunchMode.externalApplication)))),
                  Uyari(_uyari),
                  _gelis(4, AnimatedBuilder(animation: _titre, builder: (_, cocuk) => Transform.translate(offset: Offset(sin(_titre.value * pi * 5) * 7 * (1 - _titre.value), 0), child: cocuk), child: Dugme(c(b.dugme), key: _dugme, boy: 54, enAz: _ad == 'posta' ? 0 : 420, is_: _ad == 'posta' ? _postaAc : _gonder))),
                  _parca('tekrar', 5, Padding(padding: const EdgeInsets.only(top: 14), child: Center(child: Dokun(basinca: _kalan > 0 ? null : _tekrar, child: Padding(padding: const EdgeInsets.all(10), child: Text(_kalan > 0 ? '${c('Tekrar gönder')} (0:${'$_kalan'.padLeft(2, '0')})' : c('Tekrar gönder'), style: tip(15, w6, _kalan > 0 ? yaziAcik : koyuYesil))))))),
                  _parca('sosyal', 5, Column(children: [
                    Padding(padding: EdgeInsets.symmetric(vertical: g.height < 620 ? 3 : kisa ? 11 : 16), child: Row(children: [const Expanded(child: _Cizgi()), Padding(padding: const EdgeInsets.symmetric(horizontal: 14), child: Text(c('ya da'), style: tip(14.5, w5, yaziAcik))), const Expanded(child: _Cizgi())])),
                    Row(children: [for (final (i, m) in const ['Google', 'Apple', 'LinkedIn'].indexed) ...[if (i > 0) const SizedBox(width: 9), Expanded(child: _Sosyal(m, () => _sosyal(m)))]]),
                    const SizedBox(height: 10),
                  ])),
                ]),
                Column(children: [
                  _parca('uye', 6, _alt(c('Henüz hesabınız yok mu?'), _bag(c('Hesap oluştur'), () => _git('uyelik'), yazi))),
                  _parca('donus', 6, _alt(_ad == 'uyelik' || _ad == 'katil' ? c('Zaten hesabınız var mı?') : c('Şifrenizi hatırladınız mı?'), _bag(c('Giriş yap'), () => _git('giris'), yazi))),
                ]),
              ]))),
            )),
            // Logo açılışta ortadadır, sonra küçülerek sol üste gider
            AnimatedBuilder(animation: Listenable.merge([_gel, _gec, _kapla, _kay]), builder: (_, _) {
              final t = egri.transform((_gel.value * 1250 / 760).clamp(0.0, 1.0)), en = lerpDouble(g.width * .58, 116, t)!, h = en / logoOran, gor = _ad == 'giris' ? _gec.value : _once == 'giris' ? 1 - _gec.value * 2 : 0.0;
              return Positioned(left: lerpDouble((g.width - en) / 2, kenar, t), top: lerpDouble(g.height * .46 - h / 2, pay.top + 14, t)! - _kayma, child: IgnorePointer(child: Opacity(opacity: (gor * (1 - _kapla.value * 2)).clamp(0.0, 1.0), child: Logo(en: en, an: _logo, renk: _gel))));
            }),
            AnimatedBuilder(animation: _kay, builder: (_, cocuk) => Positioned(top: pay.top + 10 - _kayma, left: kenar, right: kenar, height: 42, child: cocuk!), child: AnimatedBuilder(animation: Listenable.merge([_gel, _kapla]), builder: (_, cocuk) => Opacity(opacity: (((_gel.value - .5) * 2).clamp(0.0, 1.0) * (1 - _kapla.value * 2.4)).clamp(0.0, 1.0), child: cocuk), child: Row(children: [
              AnimatedSwitcher(duration: const Duration(milliseconds: 260), child: _ad == 'giris' ? const SizedBox() : _hap(key: const ValueKey('geri'), c('Geri'), () => _git('giris'), simge: 'solok')),
              const Spacer(),
              _dilHap(),
            ]))),
            if (_tanitim) Positioned.fill(child: Tanitim(bitti: _tanitildi, dilDugmesi: _dilHap())),
          ]);
        }),
      )),
    );
  }
  double get _kayma => _kay.hasClients ? _kay.offset : 0; // üst çubuk sayfayla birlikte kayar
  Widget _dilHap() => _hap(diller[dil]!, () async { final d = await secimSor(c('Dil'), diller, dil); if (d != null) oturum.dilSec(d); }, etiket: '${c('Dil')}, ${diller[dil]}');
  Widget _hap(String yazisi, VoidCallback f, {Key? key, String? simge, String? etiket}) => Dokun(key: key, etiket: etiket ?? yazisi, basinca: f, child: Container(height: 41, padding: const EdgeInsets.symmetric(horizontal: 17), decoration: const Kabartma.koyu(), child: Row(mainAxisSize: MainAxisSize.min, children: [if (simge != null) ...[Ikon(simge, boy: 18, renk: Colors.white), const SizedBox(width: 8)], Text(yazisi, style: tip(14.5, w6, Colors.white))])));
  Widget _alt(String yazi, Widget bag) => FittedBox(fit: BoxFit.scaleDown, child: Row(mainAxisSize: MainAxisSize.min, children: [Text(yazi, style: tip(15, FontWeight.w400, yaziAcik)), bag]));
}

class _Cizgi extends StatelessWidget {
  const _Cizgi();
  @override
  Widget build(BuildContext context) => Container(height: 1.2, color: koyuYesil.withValues(alpha: .2));
}

class _Sosyal extends StatelessWidget {
  const _Sosyal(this.ad, this.basinca);
  final String ad;
  final VoidCallback basinca;
  @override
  Widget build(BuildContext context) => Dokun(etiket: c('{ad} ile devam et', {'ad': ad}), kucul: .97, basinca: basinca, child: Container(
        height: 52, padding: const EdgeInsets.symmetric(horizontal: 12), alignment: Alignment.center, decoration: const Kabartma.cam(),
        child: FittedBox(fit: BoxFit.scaleDown, child: Row(mainAxisSize: MainAxisSize.min, children: [Marka(ad, boy: 20), const SizedBox(width: 8), Text(ad, style: tip(15, w6))])),
      ));
}

// Bağlantı gönderildi: büyük zarf, adres ve kısa bilgi
class _Gonderildi extends StatelessWidget {
  const _Gonderildi(this.adres);
  final String adres;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(top: 28, bottom: 30), child: Column(children: [
        TweenAnimationBuilder<double>(tween: Tween(begin: .7, end: 1), duration: const Duration(milliseconds: 620), curve: Curves.easeOutBack, builder: (_, t, w) => Transform.scale(scale: t, child: w), child: SizedBox(width: 144, height: 144, child: Stack(children: [
          Container(alignment: Alignment.center, decoration: const Kabartma(ust: Color(0xFFFBFDFA), alt: Color(0xFFCFE3D2), isik: Colors.white, kenar: Color(0xE6FFFFFF), kalin: 2.5, golge: BoxShadow(color: Color(0x33304236), blurRadius: 26, offset: Offset(0, 12))), child: const Ikon('posta', boy: 58, renk: koyuYesil)),
          Positioned(right: 0, bottom: 4, child: Container(width: 44, height: 44, alignment: Alignment.center, decoration: const Kabartma(ust: Color(0xFFE6F1E7), alt: Color(0xFFA9CBAF), isik: Colors.white, kenar: Colors.white, kalin: 2.5, golge: BoxShadow(color: Color(0x33304236), blurRadius: 10, offset: Offset(0, 4))), child: const TikCiz(boy: 22, bekle: .45))),
        ]))),
        const SizedBox(height: 22),
        Text(adres, textAlign: TextAlign.center, style: tip(18.5, w7)),
        const SizedBox(height: 6),
        ConstrainedBox(constraints: const BoxConstraints(maxWidth: 250), child: Text(c('Birkaç dakika içinde gelmezse gereksiz klasörüne de bakın.'), textAlign: TextAlign.center, style: tip(15, FontWeight.w400, yaziAcik, 1.4))),
      ]));
}

class _Zemin extends CustomPainter {
  _Zemin(this.uye, this.alt, this.gir, this.kapla, this.z);
  final double uye, alt, gir, kapla, z;
  @override
  void paint(Canvas t, Size s) {
    final k = egri.transform((gir * 1250 / 1000).clamp(0.0, 1.0)), tam = s.height + 60;
    // Düz renkli açılış alanı yukarı çekilir, altından açık sayfa gelir. Aynı anda dalgalar köşeye süpürülür.
    if (gir > 0) zeminCiz(t, s, z, gir: k);
    final y = lerpDouble(lerpDouble(tam, alt, k)!, tam, kapla)!, renk = Color.lerp(acilisRengi, Color.lerp(gece, yesil, uye), Curves.easeOut.transform((gir * 2.2).clamp(0, 1)))!;
    t..save()..clipPath(koyuAlan(s, y, z, dalga: 24 * (1 - uye), kose: 30 * uye))..drawRect(Offset.zero & s, Paint()..color = Color.lerp(renk, gece, kapla)!);
    koseDalgasi(t, s, z, k: egri.transform((gir * 1.15).clamp(0, 1)), uye: uye, boy: 145 * (1 - kapla * .3));
    t.restore();
  }
  @override
  bool shouldRepaint(_Zemin o) => true;
}

// Alan açılıp kapanırken boyu ve görünürlüğü birlikte değişir, öbür alanlar kayarak yer açar
class _Acilir extends StatelessWidget {
  const _Acilir({required this.acik, required this.child});
  final bool acik;
  final Widget child;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(end: acik ? 1 : 0), duration: const Duration(milliseconds: 520), curve: egri,
        builder: (_, t, cocuk) => t == 0 ? const SizedBox() : t == 1 ? cocuk! : ClipRect(clipBehavior: Clip.hardEdge, child: Align(alignment: Alignment.topCenter, heightFactor: t, child: Opacity(opacity: (t * 1.6 - .6).clamp(0, 1), child: cocuk))),
        child: ExcludeFocus(excluding: !acik, child: child),
      );
}
