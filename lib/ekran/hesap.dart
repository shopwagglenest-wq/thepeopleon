// by-code yuEZ
// Hesap ve menü: kişinin kendi ekranı, yönetim ekranlarına buradan gidilir.
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../arac.dart';
import '../biyo.dart';
import '../oturum.dart';
import '../parca/butun.dart';
import '../parca/kabartma.dart';
import '../parca/alan.dart';
import '../parca/ikon.dart';
import '../parca/parca.dart';
import '../parca/sayfa.dart';
import '../sunucu.dart';
import '../tema.dart';
import 'arama.dart';
import 'basvurular.dart';
import 'firmalar.dart';
import 'giris.dart';
import 'foto.dart';
import 'guvenlik.dart';
import 'havuz.dart';
import 'kabuk.dart';
import 'ortak.dart';
import 'talepler.dart';
import 'yazilar.dart';
import 'yonetim.dart';

const _rol = {'admin': 'The PeopleOn', 'acenta': 'Acenta', 'otel': 'Otel', 'personel': 'Personel', 'seo': 'SEO Editörü', 'yonetici': 'Yönetici adayı'};

final _yuzVar = ValueNotifier(false);
Future<void> _kilit() async {
  if (!await Biyo.sor()) return;
  await oturum.kilitSec(!oturum.kilit);
  haber(oturum.kilit ? c('Uygulama artık yüzünüzle açılır.') : c('Yüz tanıma ile giriş kapandı.'));
}

class Hesap extends StatelessWidget {
  const Hesap({super.key});
  @override
  Widget build(BuildContext context) {
    Biyo.hazir().then((v) => _yuzVar.value = v);
    final b = oturum.ben!, rol = oturum.rol;
    final ekranlar = <(String, String, Widget)>[
      if (rol == 'admin') ('basvurular', 'Başvurular', const Basvurular()), if (['admin', 'acenta', 'otel'].contains(rol)) ('talepler', talepAdi, const Talepler()), if (['admin', 'otel'].contains(rol)) ('arama', 'Yönetici Arama', const Arama()),
      if (rol == 'admin') ...[('ekip', 'Yönetici havuzu', const Havuz()), ('firmalar', 'Firmalar', const Firmalar()), ('belgeler', 'Belge Listesi', const BelgeListesi()), ('adaylar', 'Ekip', const Ekip()), ('dosya', 'Rehber yazıları', const Yazilar()), ('seo', 'Site metinleri', const Metinler()), ('ayarlar', 'Site Ayarları', const Ayarlar()), ('kayitlar', 'Kayıtlar', const Kayitlar())],
    ];
    Widget satir(String s, String ad, VoidCallback f, {String? sag, bool kotu = false, Widget? uc}) => Butun(child: Dokun(basinca: f, kucul: .985, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11), child: Row(children: [SizedBox(width: 30, height: 34, child: Center(child: Ikon(s, boy: 24, renk: kotu ? kirmizi : koyuYesil))), const SizedBox(width: 14), Expanded(child: Text(ad, style: tip(16, w5, kotu ? kirmizi : yazi))), if (sag != null) Text(sag, style: tip(15, FontWeight.w400, yaziAcik)), const SizedBox(width: 8), if (uc != null) uc else if (!kotu) const Ikon('ok', boy: 15, renk: Color(0xFFA9AFA9))]))));
    return Sayfa(
      baslik: b['ad'], ortada: true, baslikYeri: 77, baslikBoy: 25, alt: b['eposta'] ?? b['firma'] ?? c(_rol[rol]!), ustBoy: ekranlar.isEmpty ? 14 : 34, kose: ekranlar.isEmpty ? 30 : 0, dalga: 8, sol: const SizedBox(width: 48), sag: zil(), dipte: dipPayi,
      yuz: ListenableBuilder(listenable: oturum, builder: (_, _) { final k = oturum.ben ?? b; return BuyukYuz(Yuz.k(k, boy: 90), basinca: () => fotoDegistir(Yuz.k(k, boy: 52), yol: '/foto', var_: k['foto'] != null, bitti: (f) { oturum.fotoDegisti(f); yenileHepsi(); })); }),
      icerik: [
        if (ekranlar.isEmpty) const SliverToBoxAdapter(child: SizedBox(height: 26))
        // Az sayıda sayfa ızgarada boşluk bırakır, satır olarak durur
        else if (ekranlar.length < 4) kutu(Kart(ic: const EdgeInsets.symmetric(vertical: 8), child: Column(children: [for (final (s, ad, w) in ekranlar) satir(s, c(ad), () => git(w))])))
        else kutu(Kart(ic: const EdgeInsets.fromLTRB(8, 20, 8, 8), child: LayoutBuilder(builder: (context, k) { final n = dil == 'tr' && k.maxWidth > 320 ? 4 : 3; return Wrap(children: [for (final (s, ad, w) in ekranlar) SizedBox(width: k.maxWidth / n, child: Butun(child: Dokun(basinca: () => git(w), etiket: c(ad), kucul: .92, child: Padding(padding: const EdgeInsets.only(bottom: 16, left: 3, right: 3), child: Column(children: [Container(width: 54, height: 54, alignment: Alignment.center, decoration: const Kabartma.nane(), child: Ikon(s, boy: 27, renk: koyuYesil)), const SizedBox(height: 8), Kelimeli(c(ad), ortada: true, satir: 2, stil: tip(12.5, w5, yazi, 1.25))])))))]); }))),
        if (rol == 'personel') kutu(const _Bilgilerim()),
        kutu(Bolum(c('Hesabım'))),
        kutu(Kart(ic: const EdgeInsets.symmetric(vertical: 8), child: Column(children: [
          satir('dunya', c('Dil'), () async { final d = await secimSor(c('Dil'), diller, dil); if (d != null) { onbellek.clear(); oturum.dilSec(d); } }, sag: diller[dil]),
          satir('kilit', c('Şifreyi değiştir'), () => formAc(baslik: c('Şifreyi değiştir'), dugme: c('Kaydet'), alanlar: [Alan('eski', c('Şu anki şifreniz')), Alan('yeni', c('Yeni şifre')), Alan('_', c('En az 10 karakter kullanın.'), tur: 'not')], gonder: (v) async { await sunucu.gonder('/sifre', v); haber(c('Şifreniz değişti.')); })),
          ListenableBuilder(listenable: Listenable.merge([oturum, _yuzVar]), builder: (_, _) => _yuzVar.value ? satir('yuz', c('Yüz tanıma ile giriş'), _kilit, uc: Salter(oturum.kilit)) : const SizedBox()),
          satir('kalkan', c('Hesap güvenliği'), () => git(const Guvenlik())),
          satir('dosya', c('Aydınlatma metni'), () => launchUrl(Uri.parse('$adres${kvkkYolu[dil]}'), mode: LaunchMode.externalApplication)),
        ]))),
        kutu(Kart(ic: const EdgeInsets.symmetric(vertical: 8), child: Column(children: [
          satir('cik', c('Çıkış yap'), oturum.cik),
          if (rol == 'yonetici') satir('cop', c('Üyeliğimi ve CV\'mi sil'), () => eminMi(c('Üyeliğinizi silmek istiyor musunuz?'), c('Bilgileriniz, CV\'niz ve süreçleriniz kalıcı olarak silinir.'), () async { await sunucu.gonder('/profil/sil'); await oturum.cik(); }, c('Kalıcı olarak sil')), kotu: true)
          else if (rol != 'admin') satir('cop', c('Hesabımın silinmesini iste'), () => eminMi(c('Hesabımın silinmesini iste'), c('İsteğiniz The PeopleOn ekibine iletilir. Ekip hesabınızı ve bilgilerinizi siler.'), () async { await sunucu.gonder('/hesap-sil'); haber(c('İsteğiniz iletildi.')); }, c('İsteği gönder')), kotu: true),
        ]))),
      ],
    );
  }
}

// Personelin kendi bilgileri ve CV'si. Dosya bakanlığa gidene kadar kendisi düzeltir.
class _Bilgilerim extends StatefulWidget {
  const _Bilgilerim();
  @override
  State<_Bilgilerim> createState() => _BilgilerimState();
}

class _BilgilerimState extends State<_Bilgilerim> {
  J? _d = onbellek['belgelerim'];
  @override
  void initState() { super.initState(); _al(); yenileyici.addListener(_al); }
  @override
  void dispose() { yenileyici.removeListener(_al); super.dispose(); }
  Future<void> _al() async {
    try { final d = await sunucu.al('/adaylar/${oturum.ben!['aday_id']}'); onbellek['belgelerim'] = d; if (mounted) setState(() => _d = d); } on Hata { /* eldeki bilgi durur */ }
  }
  void _duzenle(J a) => formAc(baslik: c('Bilgilerim'), dugme: c('Kaydet'), alanlar: [Alan('telefon', c('Telefon'), tur: 'tel', deger: a['telefon'], enCok: 30), Alan('dil', c('Konuştuğum diller'), gerekli: false, deger: a['dil'], enCok: 120), Alan('deneyim', c('Deneyim (yıl)'), tur: 'sayi', enCok: 2, deger: a['deneyim'])],
      gonder: (v) async { await sunucu.gonder('/adaylar/${a['id']}/bilgim', v); haber(c('Bilgileriniz kaydedildi')); yenileHepsi(); });
  Widget _satir(String simge, String ad, String deger, {bool ilk = false, Widget? sag}) => Container(
        padding: const EdgeInsets.symmetric(vertical: 10), decoration: BoxDecoration(border: ilk ? null : const Border(top: BorderSide(color: Color(0x1F3A5542)))),
        child: Row(children: [Simge(simge, boy: 44), const SizedBox(width: 14), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(ad, style: tip(14, FontWeight.w400, yaziAcik)), Text(deger, style: tip(16, w6))])), ?sag]),
      );
  @override
  Widget build(BuildContext context) {
    final d = _d;
    if (d == null) return const SizedBox();
    final a = d['aday'] as J, cv = [for (final b in d['belgeler']) if (b['tur'] == 'cv') b as J].firstOrNull;
    return Column(children: [
      Kart(ic: const EdgeInsets.fromLTRB(16, 14, 16, 6), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Butun(child: SizedBox(height: 44, child: Row(children: [Expanded(child: Text(c('Bilgilerim'), style: tip(18, w7))), if (d['bilgim'] == true) Kucuk(c('Düzenle'), simge: 'kalem', basinca: () => _duzenle(a))]))),
        for (final (i, (s, ad, v)) in [('telefon', 'Telefon', '${a['telefon'] ?? ''}'), ('dil', 'Konuştuğum diller', dilAdlari('${a['dil'] ?? ''}')), ('canta', 'Deneyim', c('{n} yıl', {'n': a['deneyim'] ?? 0}))].indexed) Butun(child: _satir(s, c(ad), v.isEmpty ? '-' : v, ilk: i == 0)),
      ])),
      if (cv != null) Kart(ic: const EdgeInsets.symmetric(horizontal: 16, vertical: 4), basinca: () => sekme.value = 'belgeler', child: _satir('dosya', c('CV dosyam'), switch (cv['durum']) { 'onay' => c('Onaylandı'), 'bekliyor' => c('İnceleniyor'), 'ret' => c('Reddedildi'), _ => c('Bu belge henüz yüklenmedi.') }, ilk: true, sag: const Ikon('ok', boy: 17, renk: yaziAcik))),
    ]);
  }
}
