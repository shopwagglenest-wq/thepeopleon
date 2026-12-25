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
      if (rol == 'admin') ('basvurular', 'Başvurular', const Basvurular()), if (['admin', 'acenta', 'otel'].contains(rol)) ('talepler', 'Talepler', const Talepler()), if (['admin', 'otel'].contains(rol)) ('arama', 'Yönetici Arama', const Arama()),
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
