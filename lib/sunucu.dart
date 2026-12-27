// by-code yuEZ
// Sunucuyla konuşan tek yer. Uygulama yalnız veri alır ve gönderir.
import 'dart:async';
import 'dart:convert';
import 'dart:io' hide BytesBuilder;
import 'dart:typed_data';
import 'arac.dart';

const adres = String.fromEnvironment('SUNUCU', defaultValue: 'https://thepeopleon.com');

class Hata implements Exception {
  Hata(this.mesaj, [this.kod = 0]);
  final String mesaj;
  final int kod;
  @override
  String toString() => mesaj;
}

class Dosya {
  Dosya(this.ad, this.icerik);
  final String ad;
  final List<int> icerik;
}

class Sunucu {
  final _istemci = HttpClient()..connectionTimeout = const Duration(seconds: 12)..idleTimeout = const Duration(seconds: 4)..userAgent = 'PeopleOn/1';
  String? anahtar;
  void Function()? oturumBitti;

  // Ağ değişince eski bağlantı kopmuş olabilir. Okuma isteği iki kez daha denenir, yazma isteği iki kez gitmesin diye denenmez.
  Future<HttpClientResponse> _iste(String yol, {Object? govde, Dosya? dosya, String alan = 'dosya', int hak = 2}) async {
    try {
      final yaz = govde != null || dosya != null, i = await _istemci.openUrl(yaz ? 'POST' : 'GET', Uri.parse('$adres/panel/api$yol'));
      i.followRedirects = false;
      i.headers..set('x-panel', '1')..set('x-dil', dil);
      if (anahtar != null) i.headers.set('cookie', 'panel=$anahtar');
      if (dosya != null) {
        final sinir = 'yuez${DateTime.now().microsecondsSinceEpoch}', ad = dosya.ad.replaceAll(RegExp(r'["\r\n]'), '_');
        final b = BytesBuilder();
        for (final e in (govde as Map? ?? {}).entries) { b.add(utf8.encode('--$sinir\r\ncontent-disposition: form-data; name="${e.key}"\r\n\r\n${e.value}\r\n')); }
        b..add(utf8.encode('--$sinir\r\ncontent-disposition: form-data; name="$alan"; filename="$ad"\r\ncontent-type: application/octet-stream\r\n\r\n'))..add(dosya.icerik)..add(utf8.encode('\r\n--$sinir--\r\n'));
        i.headers.set('content-type', 'multipart/form-data; boundary=$sinir');
        i.contentLength = b.length;
        i.add(b.takeBytes());
      } else if (yaz) {
        final b = utf8.encode(jsonEncode(govde));
        i.headers.set('content-type', 'application/json');
        i.contentLength = b.length;
        i.add(b);
      }
      return await i.close().timeout(const Duration(seconds: 45));
    } on Exception catch (e) {
      if (hak > 0 && govde == null && dosya == null && e is HttpException) return _iste(yol, hak: hak - 1);
      throw Hata(c('Bağlantı kurulamadı. İnternetinizi kontrol edin.'));
    }
  }

  Future<J> _oku(HttpClientResponse y) async {
    J j = {};
    try { j = jsonDecode(await utf8.decodeStream(y)) as J; } catch (_) { /* boş yanıt */ }
    if (y.statusCode >= 300) {
      if (y.statusCode == 401 && anahtar != null) oturumBitti?.call();
      throw Hata(c(j['hata'] as String? ?? 'İşlem yapılamadı. Lütfen tekrar deneyin.'), y.statusCode);
    }
    for (final k in y.headers['set-cookie'] ?? const <String>[]) {
      final m = RegExp(r'^panel=([\w-]*)').firstMatch(k);
      if (m != null) anahtar = m[1]!.isEmpty ? null : m[1];
    }
    return j;
  }

  Future<J> al(String yol, [Map<String, Object?> soru = const {}]) async {
    final s = {for (final e in soru.entries) if (e.value != null && e.value != '') e.key: '${e.value}'};
    return _oku(await _iste(s.isEmpty ? yol : '$yol?${Uri(queryParameters: s).query}'));
  }

  Future<J> gonder(String yol, [Object govde = const <String, Object?>{}]) async => _oku(await _iste(yol, govde: govde));
  Future<J> yukle(String yol, Dosya dosya, {String alan = 'dosya', J? govde}) async => _oku(await _iste(yol, dosya: dosya, alan: alan, govde: govde));

  Future<Uint8List> resim(String ad) async {
    final y = await _iste('/foto/$ad');
    if (y.statusCode != 200) { await y.drain<void>(); throw Hata(c('Fotoğraf bulunamadı.'), y.statusCode); }
    final b = BytesBuilder(copy: false);
    try { await y.forEach(b.add); } catch (_) { throw Hata(c('Bağlantı kurulamadı. İnternetinizi kontrol edin.')); }
    return b.takeBytes();
  }

  // Belgeyi telefonun geçici klasörüne indirir
  Future<File> indir(String yol) async {
    final y = await _iste(yol);
    if (y.statusCode != 200) { await _oku(y); throw Hata(c('Belge bulunamadı.'), y.statusCode); }
    const uzanti = {'pdf': 'pdf', 'jpeg': 'jpg', 'png': 'png', 'msword': 'doc'};
    final tur = y.headers.contentType?.subType ?? '', dosya = File('${Directory.systemTemp.path}/peopleon-${DateTime.now().millisecondsSinceEpoch}.${uzanti[tur] ?? 'docx'}');
    await y.pipe(dosya.openWrite());
    return dosya;
  }
}

final sunucu = Sunucu();
