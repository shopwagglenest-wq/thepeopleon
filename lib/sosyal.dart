// by-code yuEZ
// Google ve LinkedIn ile giriş. Hesap telefonun kendi tarayıcı penceresinde onaylanır, uygulama şifreyi hiç görmez.
import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'arac.dart';
import 'sunucu.dart';

class Sosyal {
  static const _tekrar = 'Giriş tamamlanamadı. Lütfen tekrar deneyin.';
  static const _sorun = {'eposta': 'Bu hesabın doğrulanmış bir e-posta adresi yok. E-postanızla giriş yapın.'};

  // Tek kullanımlık bilet döner. Kişi vazgeçerse null.
  static Future<J?> ac(String ad) async {
    final kod = ad.toLowerCase();
    var acik = const [];
    try { acik = (await sunucu.al('/sosyal'))['acik'] as List; } on Hata catch (e) { if (e.kod == 0) rethrow; }
    if (!acik.contains(kod)) throw Hata(c('{ad} ile giriş yakında açılacak.', {'ad': ad}), 1);
    final r = Random.secure(), sozcuk = base64Url.encode(List.generate(32, (_) => r.nextInt(256)));
    final String donus;
    try {
      donus = await FlutterWebAuth2.authenticate(url: '$adres/panel/api/sosyal/$kod/git?uygulama=1&dil=$dil&ozet=${sha256.convert(utf8.encode(sozcuk))}', callbackUrlScheme: 'com.thepeopleon.app');
    } on PlatformException catch (e) {
      if (e.code == 'CANCELED') return null;
      throw Hata(c(_tekrar));
    }
    final v = Uri.parse(donus).queryParameters;
    if (v['sorun'] == 'vazgec') return null;
    if (v['bilet'] == null) throw Hata(c(_sorun[v['sorun']] ?? _tekrar));
    return {'bilet': v['bilet'], 'dogrula': sozcuk};
  }
}
