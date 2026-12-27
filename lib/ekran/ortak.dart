// by-code yuEZ
// Birkaç ekranda kullanılan aday parçaları: satır, süreç adımları, yapılacak iş, arama ve belge açma.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:open_filex/open_filex.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../arac.dart';
import '../oturum.dart';
import '../parca/butun.dart';
import '../parca/alan.dart';
import '../parca/ikon.dart';
import '../parca/kabartma.dart';
import '../parca/parca.dart';
import '../parca/sayfa.dart';
import '../sunucu.dart';
import '../tema.dart';
import 'aday.dart';
import 'sohbet.dart';

const asamaIkon = {'basvuru': 'basvurular', 'mulakat': 'gorusme', 'otel': 'firmalar', 'evrak': 'belgeler', 'vize': 'vize', 'bakanlik': 'banka', 'izin': 'muhur', 'ret': 'ret', 'ucus': 'ucak', 'cikti': 'cik'};

// Dar yerlerde görünen kısa adım adları
const asamaKisa = {'basvuru': 'Başvuru', 'mulakat': 'Mülakat', 'otel': 'Otel Onayı', 'evrak': 'Evrak', 'vize': 'Vize', 'bakanlik': 'Bakanlık', 'izin': 'İzin', 'ret': 'Ret', 'ucus': 'Uçuş', 'cikti': 'Ayrıldı'};

// Sırası gelen iş, herkesin kendi rolüne göre
String yapilacak(J a) {
  final s = a['asama'];
  return c(switch (oturum.rol) {
    'admin' => switch (s) { 'evrak' => 'Belgeleri kontrol et', 'vize' => 'Bakanlık başvurusunu yap', 'bakanlik' => 'Bakanlık sonucunu sor', 'otel' => 'Otel onayını al', _ => 'Süreci takip et' },
    'acenta' => switch (s) { 'basvuru' => 'Mülakata al', 'mulakat' => 'Otele sun', 'evrak' => 'Belgeleri tamamla', 'vize' => 'Referans kodunu gir', 'izin' => 'Uçuş bilgisini gir', _ => 'Süreci takip et' },
    _ => switch (s) { 'otel' => 'Adayı değerlendir', 'ucus' => a['lojman'] == null ? 'Transfer ve lojmanı planla' : 'İşe başladığını bildir', _ => 'Süreci takip et' },
  });
}
String gunYazi(int n) => n <= 0 ? c('Bugün') : c('{n} gün', {'n': n});
Widget gunEtiketi(J a) { final n = kacGun(a['guncel']); return Etiket(gunYazi(n), enAz: 70, tur: n >= 3 ? 'sari' : ''); }
String isYeri(J a) => '${c(a['pozisyon'])}, ${ulke(a['ulke'])}';

List<(String kod, String ad, String hal)> adimlar(J a) {
  final s = a['asama'] as String;
  if (s == 'cikti') return [('basvuru', oturum.etiket('basvuru'), 'bitti'), ('cikti', oturum.etiket('cikti'), 'simdi')];
  final l = [for (final x in oturum.asamalar) if (x[0] != 'cikti' && x[0] != (s == 'ret' ? 'izin' : 'ret')) x], yer = l.indexWhere((x) => x[0] == s);
  return [for (final (i, x) in l.indexed) (x[0] as String, c(x[1]), i < yer || a['isbasi'] != null ? 'bitti' : i == yer ? 'simdi' : '')];
}

class AdaySatiri extends StatelessWidget {
  const AdaySatiri(this.a, {super.key, this.isle = false});
  final J a;
  final bool isle; // işlerde kaç gündür beklediği, listede adımı görünür
  @override
  Widget build(BuildContext context) => Kaydir(
        eylemler: [
          if ('${a['telefon'] ?? ''}'.isNotEmpty) ('telefon', c('Ara'), orta, () => ara(a['telefon'])),
          ('mesajlar', c('Mesaj'), yesil, () => dene(() => mesajYaz(a))),
          if (oturum.admin) ('cop', c('Sil'), kirmizi, () => adaySil(a)),
        ],
        child: Satir(bas: Yuz.k(a), baslik: a['ad'], altSatir: 2, alt: isle ? yapilacak(a) : isYeri(a), sag: isle ? gunEtiketi(a) : Etiket(c(asamaKisa[a['asama']]!), enAz: 88, tur: ['ret', 'cikti'].contains(a['asama']) ? 'kotu' : a['asama'] == 'bakanlik' ? 'sari' : ''), basinca: () => git(AdayEkrani(a['id'], a))),
      );
}

// Kartta görünen durum: sıra kişideyse ne yapacağı, değilse adayın bulunduğu adım
const _sira = {
  'admin': {'evrak': 'Belge onayı bekliyor', 'vize': 'Bakanlık başvurusu yapılacak', 'bakanlik': 'Bakanlıkta {n} gün geçti'},
  'acenta': {'basvuru': 'Mülakata alın', 'mulakat': 'Otele sunun', 'evrak': 'Belge eksik', 'vize': 'Referans kodu girin', 'izin': 'Uçuş bilgisi girin'},
  'otel': {'otel': 'Onayınızı bekliyor'},
};
String durumYazi(J a) {
  final s = a['asama'];
  if (a['isbasi'] != null) return c('İşe başladı');
  if (a['bekliyor'] == true && s == 'ucus') return c(a['lojman'] == null ? 'Lojmanı planlayın' : 'İşe başlamasını onaylayın');
  final is_ = a['bekliyor'] == true ? (_sira[oturum.rol] ?? const {})[s] : null;
  return is_ == null ? oturum.etiket(s) : c(is_, {'n': a['gecen'] ?? 0});
}

class BilgiSatiri extends StatelessWidget {
  const BilgiSatiri(this.l, {super.key});
  final List<(String simge, String metin)> l;
  @override
  Widget build(BuildContext context) => Wrap(spacing: 15, runSpacing: 6, children: [for (final (s, m) in l) Row(mainAxisSize: MainAxisSize.min, children: [Ikon(s, boy: 18, renk: yesil), const SizedBox(width: 6), Flexible(child: Text(m, style: tip(14)))])]);
}

// Firmanın baş harfleri
class HarfKutusu extends StatelessWidget {
  const HarfKutusu(this.ad, {super.key});
  final String ad;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(child: Container(width: 52, height: 52, alignment: Alignment.center, decoration: const Kabartma.nane(r: 17), child: Text(bas(ad), textScaler: TextScaler.noScaling, style: tip(16.5, w7, koyuYesil))));
}

// Aday listesindeki kart
class AdayKarti extends StatelessWidget {
  const AdayKarti(this.a, {super.key});
  final J a;
  @override
  Widget build(BuildContext context) {
    final en = MediaQuery.sizeOf(context).width, bekler = a['bekliyor'] == true, yil = a['deneyim'] ?? 0;
    return Butun(child: Padding(padding: const EdgeInsets.fromLTRB(kenar, 0, kenar, 12), child: Kaydir(
      eylemler: [if ('${a['telefon'] ?? ''}'.isNotEmpty) ('telefon', c('Ara'), orta, () => ara(a['telefon'])), ('mesajlar', c('Mesaj'), yesil, () => dene(() => mesajYaz(a))), if (oturum.admin) ('cop', c('Sil'), kirmizi, () => adaySil(a))],
      child: YuksekKart(ic: const EdgeInsets.fromLTRB(14, 14, 14, 13), basinca: () => git(AdayEkrani(a['id'], a)), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Yuz.k(a, boy: en < 370 ? 62 : 72, kare: true), const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(a['ad'], maxLines: 2, overflow: TextOverflow.ellipsis, style: tip(17, w6)), Text(isYeri(a), maxLines: 2, overflow: TextOverflow.ellipsis, style: tip(14, FontWeight.w400, yaziAcik)), const SizedBox(height: 6),
            BilgiSatiri([if (!oturum.admin && yil > 0) ('canta', c('{n} yıl', {'n': yil})), if (!oturum.admin && '${a['dil'] ?? ''}'.isNotEmpty) ('dil', dilAdlari(a['dil'])), if (oturum.admin) ('ekip', a['acenta']), if (oturum.rol != 'otel' && a['otel'] != null) ('firmalar', a['otel'])]),
          ])),
        ]),
        const Padding(padding: EdgeInsets.symmetric(vertical: 11), child: Divider(height: 1, thickness: 1, color: Color(0x1F3A5542))),
        Row(children: [
          ConstrainedBox(constraints: BoxConstraints(maxWidth: en * .48), child: Text(durumYazi(a), style: tip(14, w6, bekler ? sariKoyu : yazi, 1.25))), const SizedBox(width: 13),
          Expanded(child: Row(children: [for (final (i, s) in adimlar(a).indexed) Expanded(child: Container(height: 6, margin: EdgeInsets.only(left: i == 0 ? 0 : 3), decoration: BoxDecoration(borderRadius: BorderRadius.circular(3), color: s.$3.isEmpty ? const Color(0xFFDDE5DB) : ['ret', 'cikti'].contains(s.$1) ? kirmizi : s.$3 == 'simdi' ? altin : yesil)))])),
          const SizedBox(width: 11), const Ikon('ok', boy: 17, renk: yaziAcik),
        ]),
      ])),
    )));
  }
}

Future<void> adaySil(J a, [VoidCallback? bitti]) => eminMi(c('Adayı sil'), c('{ad} adlı aday, belgeleri, mesajları ve hesabıyla birlikte silinir. Bu işlem geri alınamaz.', {'ad': a['ad']}), () async {
      await sunucu.gonder('/adaylar/${a['id']}/sil');
      bitti?.call(); haber(c('Aday silindi')); yenileHepsi();
    }, c('Kalıcı olarak sil'));

Future<void> ara(String? no) async {
  final t = (no ?? '').replaceAll(RegExp(r'[^\d+]'), '');
  if (t.isEmpty) { haber(c('Telefon numarası yazılmamış.'), kotu: true); return; }
  if (!await launchUrl(Uri(scheme: 'tel', path: t))) haber(c('Arama açılamadı.'), kotu: true);
}
Future<void> postaYaz(String e) async { if (!await launchUrl(Uri(scheme: 'mailto', path: e))) haber(c('E-posta uygulaması açılamadı.'), kotu: true); }

String karsi(J s) => switch (s['kanal']) {
      'acenta' => oturum.admin ? '${s['acenta']}' : 'The PeopleOn', 'otel' => oturum.admin ? '${s['otel']}' : 'The PeopleOn',
      _ => oturum.rol == 'personel' ? '${s['acenta']}, The PeopleOn' : c('Adayla konuşma'),
    };
// Adayla ilgili açık konuşma tekse hemen açılır, birden çoksa sorulur
Future<void> mesajYaz(J a, [List? kanallar]) async {
  final l = kanallar ?? (await sunucu.al('/adaylar/${a['id']}'))['kanallar'] as List;
  if (l.isEmpty) throw Hata(c('Bu adayla henüz konuşma açılamıyor.'));
  final k = l.length == 1 ? l.first as String : await secimSor(c('Kiminle konuşmak istersiniz?'), {for (final x in l) '$x': x == 'personel' ? '${a['ad']}' : karsi({...a, 'kanal': x})});
  if (k == null) return;
  final r = await sunucu.gonder('/adaylar/${a['id']}/sohbet', {'kanal': k});
  git(Sohbet(r['id'], baslik: k == 'personel' ? a['ad'] : karsi({...a, 'kanal': k}), alt: k == 'personel' ? isYeri(a) : a['ad']));
}

Future<void> belgeAc(String yol) => dene(() async {
      final f = await sunucu.indir(yol), r = await OpenFilex.open(f.path);
      if (r.type != ResultType.done) throw Hata(c('Bu dosyayı açacak uygulama bulunamadı.'));
    });
String belgeSimge(J b) => const {'pasaport': 'pasaport', 'kimlik': 'pasaport', 'diploma': 'diploma', 'adli': 'adli', 'saglik': 'saglik', 'ek_sertifika': 'muhur', 'ek_dil': 'dil'}[b['tur']] ?? 'dosya';
String belgeAdi(J b) => (b['ceviri'] as Map?)?[dil] as String? ?? c(b['ad']);

Future<void> linkGoster(String yol, {String? baslik, String? aciklama}) async {
  final tam = '$adres$yol';
  await pencere<void>((b) => Padding(padding: EdgeInsets.fromLTRB(kenar, 0, kenar, MediaQuery.paddingOf(b).bottom + 18), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(padding: const EdgeInsets.symmetric(vertical: 14), child: Text(baslik ?? c('Davet bağlantısı hazır'), style: tip(22, w7))),
        Text(aciklama ?? c('Bu bağlantıyı kişiye siz iletin. 7 gün geçerlidir ve bir kez kullanılır.'), style: tip(15, FontWeight.w400, yaziAcik)),
        Container(margin: const EdgeInsets.symmetric(vertical: 16), padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)), child: Text(tam, maxLines: 3, overflow: TextOverflow.ellipsis, style: tip(14, w5))),
        Dugme(c('Paylaş'), simge: 'gonder', is_: () async { await SharePlus.instance.share(ShareParams(text: tam)); }), const SizedBox(height: 10),
        Dugme(c('Bağlantıyı kopyala'), simge: 'baglanti', renk: bej, yaziRengi: yazi, is_: () async { await Clipboard.setData(ClipboardData(text: tam)); haber(c('Bağlantı kopyalandı.')); }),
      ])));
}

// Bilgi satırları
class Bilgiler extends StatelessWidget {
  const Bilgiler(this.l, {super.key});
  final List<(String, String?)> l;
  @override
  Widget build(BuildContext context) {
    final d = [for (final x in l) if ((x.$2 ?? '').isNotEmpty) x];
    const ic = EdgeInsets.symmetric(horizontal: 18, vertical: 6);
    final satirlar = Column(children: [for (final (i, (k, v)) in d.indexed) Butun(child: Container(
          padding: const EdgeInsets.symmetric(vertical: 13), decoration: BoxDecoration(border: i == 0 ? null : const Border(top: BorderSide(color: Color(0xFFF0ECE2)))),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(flex: 4, child: Kelimeli(k, stil: tip(14.5, FontWeight.w400, yaziAcik))), const SizedBox(width: 12), Expanded(flex: 6, child: v!.contains('@') || v.startsWith('+') // e-posta ve telefon bölünmez
              ? Align(alignment: Alignment.centerRight, child: FittedBox(fit: BoxFit.scaleDown, child: Text(v, maxLines: 1, style: tip(15, w5)))) : Text(v, textAlign: TextAlign.right, style: tip(15, w5)))]),
        ))]);
    return Kart(ic: ic, child: satirlar);
  }
}

class Gecmis extends StatelessWidget {
  const Gecmis(this.l, {super.key});
  final List<(String baslik, String? metin, String alt)> l;
  @override
  Widget build(BuildContext context) => Kart(ic: const EdgeInsets.fromLTRB(18, 20, 18, 4),
        child: Column(children: [for (final (i, (b, m, a)) in l.indexed) Butun(child: IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          // Çizgi yuvarlakların altından kesilmeden geçer, en yeni kayıt dolu yeşildir
          SizedBox(width: 28, child: Stack(alignment: Alignment.topCenter, children: [
            if (i < l.length - 1) Positioned(top: 14, bottom: 0, child: Container(width: 3, color: acik)),
            if (i > 0) Positioned(top: 0, height: 14, child: Container(width: 3, color: acik)),
            Container(width: 28, height: 28, alignment: Alignment.center, decoration: i == 0 ? Kabartma.renk(yesil, golgeli: false) : const Kabartma.nane(), child: Container(width: 9, height: 9, decoration: BoxDecoration(color: i == 0 ? Colors.white : koyuYesil, shape: BoxShape.circle))),
          ])),
          const SizedBox(width: 14),
          Expanded(child: Padding(padding: const EdgeInsets.only(top: 3, bottom: 18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(b, style: tip(15.5, w6)), if ((m ?? '').isNotEmpty) Text(m!, style: tip(14.5)), const SizedBox(height: 2), Text(a, style: tip(13.5, FontWeight.w400, yaziAcik))]))),
        ])))]),
      );
}

class Halka extends StatelessWidget {
  const Halka(this.n, this.tam, {super.key, this.simge});
  final int n, tam;
  final String? simge; // boşsa ortada gün sayısı yazar
  @override
  Widget build(BuildContext context) => SizedBox(width: 50, height: 50, child: Stack(fit: StackFit.expand, children: [
        const Padding(padding: EdgeInsets.all(4), child: DecoratedBox(decoration: Kabartma.cam())),
        TweenAnimationBuilder<double>(tween: Tween(begin: 0, end: (n / tam).clamp(0.0, 1.0)), duration: const Duration(milliseconds: 900), curve: egri, builder: (_, t, _) => CircularProgressIndicator(value: t, strokeWidth: 4.5, strokeCap: StrokeCap.round, color: n >= tam ? altin : yesil, backgroundColor: const Color(0xFFC5D9C9))),
        Center(child: simge != null ? Ikon(simge!, boy: 21, renk: koyuYesil) : Text('$n', textScaler: TextScaler.noScaling, style: tip(15, w7))),
      ]));
}

class Kucuk extends StatelessWidget {
  const Kucuk(this.ad, {super.key, required this.basinca, this.simge, this.tur = ''});
  final String ad, tur; // '', iyi, kotu
  final String? simge;
  final VoidCallback basinca;
  @override
  Widget build(BuildContext context) {
    final (z, r) = switch (tur) { 'iyi' => (yesil, Colors.white), 'kotu' => (pembe, kirmizi), _ => (buz, koyuYesil) };
    return Dokun(basinca: basinca, etiket: ad, child: Container(constraints: const BoxConstraints(minHeight: 44), padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 10), decoration: tur == '' ? const Kabartma.cam() : Kabartma.renk(z, golgeli: tur == 'iyi'), child: Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [if (simge != null) ...[Ikon(simge!, boy: 18, renk: r), const SizedBox(width: 8)], Flexible(child: Text(ad, textAlign: TextAlign.center, style: tip(14.5, w6, r)))])));
  }
}
