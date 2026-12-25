// by-code yuEZ
// Giriş yapan kişi, dili ve okunmamış sayıları. Anahtar telefonun güvenli kasasında durur.
import 'dart:async';
import 'dart:convert';
import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'arac.dart';
import 'sunucu.dart';

class Oturum extends ChangeNotifier {
  static const _kasa = FlutterSecureStorage();
  J? ben;
  J? kisi; // bu telefondan en son giren kişi
  int bildirim = 0, mesaj = 0;
  J? yeni; // en son gelen okunmamış bildirim
  int? _gorulen;
  Timer? _sayac;

  String get rol => ben?['rol'] ?? '';
  bool get admin => rol == 'admin';
  int get no => ben!['id'];
  List<List> get asamalar => (ben!['tanim']['asamalar'] as List).cast<List>();
  List<String> get pozisyonlar => (ben!['tanim']['pozisyonlar'] as List).cast<String>();
  int get sure => ben!['tanim']['gun'];
  String etiket(String kod) => c(asamalar.firstWhere((a) => a[0] == kod)[1]);

  static Future<String?> _oku(String k) async { try { return await _kasa.read(key: k); } catch (_) { return null; } }
  static Future<void> _yaz(String k, String? v) async { try { v == null ? await _kasa.delete(key: k) : await _kasa.write(key: k, value: v); } catch (_) { /* kasa kapalıysa oturum yalnız bellekte kalır */ } }

  Future<void> basla() async {
    sunucu.oturumBitti = () => _kapat();
    final telefon = WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    dil = await _oku('dil') ?? (diller.containsKey(telefon) ? telefon : 'en');
    final k = await _oku('kisi');
    if (k != null) kisi = jsonDecode(k);
    sunucu.anahtar = await _oku('anahtar');
    if (sunucu.anahtar == null) return;
    // İnternet yoksa kayıtlı kişiyle açılır, ekranlar bağlanınca dolar.
    try { await kimim(); } on Hata catch (e) { final b = await _oku('ben'); if (e.kod == 0 && b != null) ben = jsonDecode(b); }
  }

  Future<void> kimim() async {
    ben = await sunucu.al('/ben');
    kisi = {'ad': ben!['ad'], 'eposta': ben!['eposta']};
    await Future.wait([_yaz('anahtar', sunucu.anahtar), _yaz('kisi', jsonEncode(kisi)), _yaz('ben', jsonEncode(ben))]);
  }

  // Ekranlar girişten sonra açılır, sayaç da o zaman başlar.
  void acildi() { notifyListeners(); say(); _sayac ??= Timer.periodic(const Duration(seconds: 15), (_) => say()); }

  Future<void> say() async {
    if (ben == null || ben!['kurulum'] == true || WidgetsBinding.instance.lifecycleState == AppLifecycleState.paused) return;
    try {
      final s = await sunucu.al('/bildirimler/sayi'), son = s['son'] as J?, id = son?['id'] as int? ?? 0;
      bildirim = s['bildirim']; mesaj = s['mesaj'];
      if (_gorulen != null && id > _gorulen!) yeni = son; // ilk girişte eski bildirim gösterilmez
      if (_gorulen == null || id > _gorulen!) _gorulen = id;
      notifyListeners();
    } catch (_) { /* sonraki turda yeniden denenir */ }
  }

  Future<void> dilSec(String k) async { dil = k; await _yaz('dil', k); notifyListeners(); }
  Future<void> unut() async { kisi = null; await _yaz('kisi', null); }
  Future<void> cik() async { try { await sunucu.gonder('/cikis'); } catch (_) { /* oturum yine de kapanır */ } _kapat(); }
  void _kapat() {
    if (ben == null && sunucu.anahtar == null) return;
    ben = null; sunucu.anahtar = null; bildirim = mesaj = 0; yeni = null; _gorulen = null;
    _sayac?.cancel(); _sayac = null;
    _yaz('anahtar', null); _yaz('ben', null);
    notifyListeners();
  }
}

final oturum = Oturum();
