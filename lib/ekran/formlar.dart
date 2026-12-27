// by-code yuEZ
// Birden çok ekranda açılan formlar: aday, talep, firma, yönetici adayı, otele gönderme.
import 'package:flutter/material.dart';
import '../arac.dart';
import '../oturum.dart';
import '../parca/alan.dart';
import '../parca/parca.dart';
import '../parca/sayfa.dart';
import '../sunucu.dart';
import 'aday.dart';
import 'adaylar.dart';
import 'arama.dart';
import 'kabuk.dart';
import 'ortak.dart';

Future<Map<String, String>> firmalar(String tur) async => {for (final f in (await sunucu.al('/firmalar'))['liste']) if (f['tur'] == tur) '${f['id']}': '${f['ad']}, ${f['sehir']}'};
Map<String, String> get pozisyonlar => {for (final p in oturum.pozisyonlar) p: c(p)};

List<Alan> _adayAlanlari([J e = const {}]) => [
      Alan('ad', c('Ad soyad'), deger: e['ad'], enCok: 120), Alan('eposta', c('E-posta'), tur: 'eposta', deger: e['eposta']), Alan('telefon', c('Telefon'), tur: 'tel', deger: e['telefon'], enCok: 30), Alan('ulke', c('Ülke'), tur: 'secim', secenek: ulkeSecenek(), deger: e['ulke']),
      Alan('dogum', c('Doğum tarihi'), tur: 'gun', deger: e['dogum']), Alan('pozisyon', c('Pozisyon'), tur: 'secim', secenek: pozisyonlar, deger: e['pozisyon']), Alan('deneyim', c('Deneyim (yıl)'), tur: 'sayi', enCok: 2, deger: e['deneyim']), Alan('dil', c('Konuştuğu diller'), gerekli: false, deger: e['dil'], enCok: 120),
    ];
void yeniAday([J eski = const {}, String yol = '/adaylar']) => dene(() async {
      final acenta = oturum.admin ? await firmalar('acenta') : const <String, String>{};
      J? acilacak;
      await formAc(baslik: c('Yeni aday'), dugme: c('Adayı ekle'), alanlar: [if (acenta.isNotEmpty) Alan('acenta', c('Acenta'), tur: 'secim', secenek: acenta), ..._adayAlanlari(eski)], gonder: (v) async {
        final r = await sunucu.gonder(yol, v);
        haber(c('Aday eklendi')); yenileHepsi();
        acilacak = {'id': r['id'], 'ad': v['ad']};
      });
      if (acilacak == null) return;
      await Future<void>.delayed(const Duration(milliseconds: 260)); // pencere kapanırken yeni adayın sayfası açılır
      git(AdayEkrani(acilacak!['id'], {'ad': acilacak!['ad']}));
    });
void adayDuzenle(J a) => formAc(baslik: c('Bilgileri düzenle'), alt: a['ad'], kisi: Yuz.k(a, boy: 52), dugme: c('Kaydet'), alanlar: _adayAlanlari(a), gonder: (v) async { await sunucu.gonder('/adaylar/${a['id']}', v); haber(c('Aday bilgileri düzenlendi')); yenileHepsi(); });

void talepFormu([J? t]) => dene(() async {
      final yer = oturum.admin && t == null ? await firmalar('otel') : const <String, String>{};
      await formAc(baslik: t == null ? c('Yeni talep') : c('Talebi düzenle'), dugme: t == null ? c('Talebi oluştur') : c('Kaydet'), alanlar: [
        if (yer.isNotEmpty) Alan('otel', c('Otel'), tur: 'secim', secenek: yer), Alan('pozisyon', c('Pozisyon'), tur: 'secim', secenek: pozisyonlar, deger: t?['pozisyon']), Alan('adet', c('Kişi sayısı'), tur: 'sayi', enCok: 3, deger: t?['adet']), Alan('baslangic', c('İşe başlama tarihi'), tur: 'gun', deger: t?['baslangic']),
        Alan('dil', c('İstenen diller'), gerekli: false, deger: t?['dil']), Alan('aciklama', c('Açıklama'), tur: 'metin', gerekli: false, deger: t?['aciklama']), Alan('lojman', c('Lojman var'), tur: 'kutu', deger: t?['lojman'] ?? false),
      ], gonder: (v) async { if (v['lojman'] != true) v.remove('lojman'); await sunucu.gonder('/talepler${t == null ? '' : '/${t['id']}'}', v); haber(t == null ? c('Talep oluşturuldu') : c('Talep düzenlendi')); yenileHepsi(); });
    });

// Acenta, mülakattaki adaylarından birini talebe sunar. Aynı meslekten olanlar üstte durur.
void adayOner(J t) => dene(() async {
      final l = <J>[];
      Object? sonra;
      do { final r = await sunucu.al('/adaylar', {'asama': 'mulakat', 'sonra': sonra}); l.addAll((r['liste'] as List).cast<J>()); sonra = r['sonra']; } while (sonra != null && l.length < 300);
      if (l.isEmpty) {
        if (!await formAc(baslik: c('Önerilecek aday yok'), dugme: c('Adaylarıma git'), metin: c('Otele yalnız mülakat aşamasındaki adaylar sunulur. Önce adayınızı ekleyin ve mülakata alın.'), gonder: (_) async {})) return;
        adaySuzgeci.value = ''; sekme.value = 'adaylar';
        return gezgin.currentState!.popUntil((r) => r.isFirst);
      }
      final uyan = l.where((a) => a['pozisyon'] == t['pozisyon']), diger = l.where((a) => a['pozisyon'] != t['pozisyon']);
      await formAc(baslik: c('Aday öner'), alt: '${t['otel']}, ${c(t['pozisyon'])}', dugme: c('Otele sun'), alanlar: [Alan('aday', c('Aday'), tur: 'secim', secenek: {for (final a in uyan.followedBy(diger)) '${a['id']}': '${a['ad']}, ${c(a['pozisyon'])}'})],
          gonder: (v) async { await sunucu.gonder('/adaylar/${v['aday']}/islem/sun', {'talep': t['id']}); haber(c('Aday otele sunuldu')); yenileHepsi(); });
    });

void yeniFirma([J eski = const {}, String? tur]) => formAc(baslik: c('Yeni firma'), dugme: c('Firmayı ekle'), alanlar: [
      Alan('tur', c('Tür'), tur: 'secim', secenek: {'acenta': c('Acenta'), 'otel': c('Otel')}, deger: tur), Alan('ad', c('Firma adı')), Alan('ulke', c('Ülke'), tur: 'secim', secenek: ulkeSecenek(), deger: tur == null ? null : 'TR'), Alan('sehir', c('Şehir'), enCok: 80),
      Alan('telefon', c('Telefon'), tur: 'tel', gerekli: false, deger: eski['telefon'], enCok: 30), Alan('kisi', c('Yetkili kişi'), deger: eski['kisi']), Alan('eposta', c('E-posta'), tur: 'eposta', deger: eski['eposta']),
    ], gonder: (v) async { final r = await sunucu.gonder('/firmalar', v); yenileHepsi(); Future.delayed(const Duration(milliseconds: 260), () => linkGoster(r['adres'])); });
void firmaDuzenle(J f) => formAc(baslik: c('Firmayı düzenle'), alt: f['ad'], kisi: Yuz(f['ad'], boy: 52, simge: 'firmalar'), dugme: c('Kaydet'), alanlar: [
      Alan('ad', c('Firma adı'), deger: f['ad']), Alan('ulke', c('Ülke'), tur: 'secim', secenek: ulkeSecenek(), deger: f['ulke']), Alan('sehir', c('Şehir'), deger: f['sehir']), Alan('telefon', c('Telefon'), tur: 'tel', gerekli: false, deger: f['telefon'], enCok: 30), Alan('kisi', c('Yetkili kişi'), deger: f['kisi']), Alan('eposta', c('E-posta'), tur: 'eposta', deger: f['eposta']),
    ], gonder: (v) async { await sunucu.gonder('/firmalar/${f['id']}', v); haber(c('Firma düzenlendi')); yenileHepsi(); });

void aramaFormu() => dene(() async {
      final yer = oturum.admin ? await firmalar('otel') : const <String, String>{};
      await formAc(baslik: c('Yeni yönetici araması'), dugme: c('Aramayı aç'), alanlar: [if (yer.isNotEmpty) Alan('otel', c('Otel'), tur: 'secim', secenek: yer), Alan('pozisyon', c('Pozisyon'), tur: 'secim', secenek: oturum.yoneticiSecenek()), Alan('dil', c('İstenen diller'), gerekli: false), Alan('aciklama', c('Beklentiler ve çalışma koşulları'), tur: 'metin'), Alan('gizli', c('Gizli arama. Adaylara otelin adı söylenmesin.'), tur: 'kutu', deger: false)],
          gonder: (v) async { if (v['gizli'] != true) v.remove('gizli'); if (v['otel'] != null) v['otel'] = int.parse(v['otel']); final r = await sunucu.gonder('/arama', v); yenileHepsi(); Future.delayed(const Duration(milliseconds: 260), () => git(AramaIci(r['id'], c(v['pozisyon'])))); });
    });

void havuzFormu([J e = const {}, String yol = '/havuz']) => formAc(baslik: c('Yeni yönetici adayı'), dugme: c('Havuza ekle'), alanlar: [
      Alan('ad', c('Ad soyad'), deger: e['ad']), Alan('pozisyon', c('Pozisyon'), tur: 'secim', secenek: oturum.yoneticiSecenek()), Alan('eposta', c('E-posta'), tur: 'eposta', deger: e['eposta']), Alan('telefon', c('Telefon'), tur: 'tel', deger: e['telefon']), Alan('sehir', c('Şehir'), gerekli: false), Alan('deneyim', c('Deneyim (yıl)'), tur: 'sayi', enCok: 2),
      Alan('dil', c('Konuştuğu diller'), gerekli: false), Alan('yazisma', c('Yazışma dili'), tur: 'secim', secenek: diller, deger: e['dil'] ?? 'tr'), if (yol == '/havuz') Alan('cv', 'CV', tur: 'dosya', gerekli: false),
    ], gonder: (v) async { final d = v.remove('cv') as Dosya?; if (d == null) { await sunucu.gonder(yol, v); } else { await sunucu.yukle(yol, d, alan: 'cv', govde: v); } haber(c('Yönetici havuzuna eklendi')); yenileHepsi(); });

void onayBagi(String yol) => Future.delayed(const Duration(milliseconds: 260), () => linkGoster(yol, baslik: c('Adaydan onay istendi'), aciklama: c('Aday onay verince otel bilgilerini görür. Bu bağlantı adaya e-postayla da gider, isterseniz kendiniz iletin. 14 gün geçerlidir.')));
// Adayı istenen otele gönderir. Otelin açık araması varsa o da seçilebilir.
void oteleGonder(J y) => dene(() async {
      final (aramalar, yerler) = await (sunucu.al('/arama'), firmalar('otel')).wait;
      await formAc(baslik: c('Otele gönder'), alt: y['ad'], kisi: Yuz.k(y, boy: 52), dugme: c('Otele gönder'), alanlar: [
        Alan('yer', c('Otel'), tur: 'secim', secenek: {for (final e in yerler.entries) 'o${e.key}': e.value, for (final a in aramalar['liste']) if (a['acik'] == true) 'a${a['id']}': c('{o}, açık arama: {p}', {'o': a['otel'], 'p': a['pozisyon']})}),
        Alan('pozisyon', c('Pozisyon'), tur: 'secim', secenek: oturum.yoneticiSecenek(y['pozisyon']), deger: y['pozisyon'], goster: (v) => !'${v['yer'] ?? ''}'.startsWith('a')), Alan('rapor', c('Otele notunuz'), tur: 'metin', gerekli: false), Alan('gizli', c('Oteli gizli tut (aday otelin adını görmesin)'), tur: 'kutu', deger: false),
        Alan('_', y['paylasim'] == true ? c('Bu aday genel izin verdi. Otel CV\'yi hemen görür.') : c('Bu aday her otel için onay istiyor. Önce adaya sorulur, onaylayınca otel CV\'yi görür.'), tur: 'not'),
      ], gonder: (v) async {
        final no = int.parse('${v['yer']}'.substring(1)), r = await sunucu.gonder('/havuz/${y['id']}/gonder', {'rapor': v['rapor'] ?? '', 'gizli': v['gizli'] == true, if ('${v['yer']}'.startsWith('a')) 'arama': no else ...{'otel': no, 'pozisyon': v['pozisyon']}});
        yenileHepsi();
        r['adres'] == null ? haber(c('Aday otele gönderildi.')) : onayBagi(r['adres']);
      });
    });

// Tam ekran form: özgeçmiş, site ayarları, yazılar
class FormSayfasi extends StatefulWidget {
  const FormSayfasi({super.key, required this.baslik, this.alt, required this.alanlar, required this.kaydet, this.on = const [], this.son = const [], this.sol, this.sag, this.dipte = 40, this.taslak});
  final String baslik;
  final String? alt, taslak; // taslak: yazılanlar bu adla saklanır, ekran değişince kaybolmaz
  final List<Alan> alanlar;
  final Future<void> Function(Map<String, dynamic>) kaydet;
  final List<Widget> on, son;
  final Widget? sol, sag;
  final double dipte;
  @override
  State<FormSayfasi> createState() => _FormSayfasiState();
}

class _FormSayfasiState extends State<FormSayfasi> {
  static final _taslaklar = <String, Map<String, dynamic>>{};
  late final _v = widget.taslak == null ? <String, dynamic>{} : _taslaklar.putIfAbsent(widget.taslak!, () => {});
  String? _uyari;
  Map<String, String> _hata = const {};
  Future<void> _kaydet() async {
    FocusScope.of(context).unfocus();
    final e = eksikler(widget.alanlar, _v);
    setState(() { _hata = e; _uyari = e.isEmpty ? null : c('İşaretli alanları doldurun.'); });
    if (e.isNotEmpty) return;
    try { await widget.kaydet({for (final x in _v.entries) x.key: x.value is String ? (x.value as String).trim() : x.value}); _taslaklar.remove(widget.taslak); } on Hata catch (e) { if (mounted) setState(() => _uyari = e.mesaj); }
  }
  @override
  Widget build(BuildContext context) => Sayfa(baslik: widget.baslik, alt: widget.alt, sol: widget.sol, sag: widget.sag, dipte: widget.dipte, kose: 28, icerik: [
        const SliverToBoxAdapter(child: SizedBox(height: 22)), ...widget.on,
        kutu(Padding(padding: const EdgeInsets.symmetric(horizontal: kenarBoslugu), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [Form_(alanlar: widget.alanlar, deger: _v, hata: _hata, degisti: () { if (_hata.isNotEmpty) setState(() => _hata = eksikler(widget.alanlar, _v)); }), const SizedBox(height: 6), Uyari(_uyari), Dugme(c('Kaydet'), is_: _kaydet)]))),
        ...widget.son,
      ]);
}
const kenarBoslugu = 20.0;
