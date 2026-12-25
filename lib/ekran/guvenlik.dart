// by-code yuEZ
// İki adımlı giriş. Yönetici hesabında zorunludur, kurulmadan başka ekran açılmaz.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../arac.dart';
import '../oturum.dart';
import '../parca/kabartma.dart';
import '../parca/alan.dart';
import '../parca/parca.dart';
import '../parca/sayfa.dart';
import '../sunucu.dart';
import '../tema.dart';
import 'ortak.dart';

class Guvenlik extends StatefulWidget {
  const Guvenlik({super.key, this.zorunlu = false});
  final bool zorunlu;
  @override
  State<Guvenlik> createState() => _GuvenlikState();
}

class _GuvenlikState extends State<Guvenlik> {
  J? _kur;
  Future<void> _kopyala(String m, String h) async { await Clipboard.setData(ClipboardData(text: m)); haber(c(h)); }
  Future<void> _yedek(List y) => pencere<void>((b) => Padding(padding: EdgeInsets.fromLTRB(kenar, 0, kenar, MediaQuery.paddingOf(b).bottom + 18), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(padding: const EdgeInsets.symmetric(vertical: 14), child: Text(c('Yedek kodlarınız'), style: tip(22, w7))), Text(c('Telefonunuza ulaşamazsanız bu kodlarla girersiniz. Her kod bir kez çalışır. Şimdi güvenli bir yere yazın, bir daha gösterilmez.'), style: tip(15, FontWeight.w400, yaziAcik)),
        Container(margin: const EdgeInsets.symmetric(vertical: 16), padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)), child: Wrap(spacing: 22, runSpacing: 12, alignment: WrapAlignment.center, children: [for (final k in y) Text('$k', style: tip(17, w6))])),
        Dugme(c('Kodları kopyala'), is_: () => _kopyala(y.join('\n'), 'Kodlar kopyalandı.')),
      ])));
  void _kod() => formAc(baslik: c('6 haneli kod'), metin: c('Uygulamadaki 6 haneli kodu yazın.'), dugme: c('Onayla ve aç'), alanlar: [Alan('kod', c('6 haneli kod'), tur: 'sayi', enCok: 6)], gonder: (v) async {
        final r = await sunucu.gonder('/iki-adim/ac', v);
        Future.delayed(const Duration(milliseconds: 280), () async { await _yedek(r['yedek']); setState(() => _kur = null); await dene(oturum.kimim); oturum.acildi(); yenileHepsi(); });
      });
  @override
  Widget build(BuildContext context) => Veriyle(anahtar: 'ikiadim', baslik: c('Hesap güvenliği'), kose: 28, alt: '\u00a0', getir: () => sunucu.al('/iki-adim'), ciz: (context, d, yenile) {
        final acik = d['acik'] == true, gizli = '${_kur?['gizli'] ?? ''}';
        Widget adim(int n, List<Widget> w) => Kart(child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Container(width: 34, height: 34, alignment: Alignment.center, decoration: const Kabartma.nane(), child: Text('$n', style: tip(15, w7, koyuYesil))), const SizedBox(width: 14), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: w))]));
        return Sayfa(baslik: c('Hesap güvenliği'), alt: '${c('İki adımlı giriş')}: ${acik ? c('Açık') : c('Kurulmadı')}', kose: 28, sol: widget.zorunlu ? const SizedBox() : null, sag: widget.zorunlu ? Yuvarlak('cik', etiket: c('Çıkış yap'), zemin: gece, basinca: oturum.cik) : null, icerik: [
          const SliverToBoxAdapter(child: SizedBox(height: 22)),
          if (acik) ...[
            kutu(Kart(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(c('Girişte şifrenizden sonra telefonunuzdaki 6 haneli kod sorulur.'), style: tip(16)), const SizedBox(height: 8), Text(c('Kalan yedek kod: {n}', {'n': d['yedek']}), style: tip(14.5, FontWeight.w400, yaziAcik))]))),
            if (d['zorunlu'] != true) kutu(Padding(padding: const EdgeInsets.symmetric(horizontal: kenar), child: Kucuk(c('İki adımlı girişi kapat'), tur: 'kotu', basinca: () => formAc(baslik: c('İki adımlı girişi kapat'), dugme: c('İki adımlı girişi kapat'), olumsuz: true, alanlar: [Alan('kod', c('6 haneli kod veya yedek kod'), enCok: 20)], gonder: (v) async { await sunucu.gonder('/iki-adim/kapat', v); yenileHepsi(); })))),
          ] else if (_kur == null) kutu(Padding(padding: const EdgeInsets.symmetric(horizontal: kenar), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (d['zorunlu'] == true) Uyari(c('Yönetici hesabını kullanmak için önce iki adımlı girişi kurun.')), Text(c('Şifreniz çalınsa bile telefonunuz olmadan kimse hesabınıza giremez. Kurulum bir dakika sürer.'), style: tip(16, FontWeight.w400, yazi, 1.5)), const SizedBox(height: 22),
              Dugme(c('Kuruluma başla'), is_: () => dene(() async { final r = await sunucu.gonder('/iki-adim/basla'); setState(() => _kur = r); })),
            ])))
          else ...[
            kutu(adim(1, [Text(c('Telefonunuza Google Authenticator veya Microsoft Authenticator uygulamasını kurun.'), style: tip(16))])),
            kutu(adim(2, [Dugme(c('Bu telefondaki uygulamada aç'), boy: 50, is_: () async { try { if (!await launchUrl(Uri.parse(_kur!['adres']), mode: LaunchMode.externalApplication)) throw Exception(); } catch (_) { haber(c('Açılmazsa bu anahtarı uygulamaya elle yazın:'), kotu: true); } }), const SizedBox(height: 14), Text(c('Açılmazsa bu anahtarı uygulamaya elle yazın:'), style: tip(14, FontWeight.w400, yaziAcik)), Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: Text(RegExp('.{1,4}').allMatches(gizli).map((m) => m[0]).join(' '), style: tip(17, w6, yazi, 1.5))), Align(alignment: Alignment.centerLeft, child: Kucuk(c('Anahtarı kopyala'), basinca: () => _kopyala(gizli, 'Anahtar kopyalandı.')))])),
            kutu(adim(3, [Text(c('Uygulamadaki 6 haneli kodu yazın.'), style: tip(16)), const SizedBox(height: 14), Dugme(c('Kodu yaz'), boy: 50, is_: _kod)])),
          ],
        ]);
      });
}
