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
  bool kilit = false, kilitli = false; // kilit: yüz tanıma açık, kilitli: şu an soruluyor
  bool tanitildi = false; // ilk açılıştaki tanıtım bir kez görünür
  bool _sorulacak = false;
  DateTime? _cikti;
  Timer? _sayac;

  String get rol => ben?['rol'] ?? '';
  bool get admin => rol == 'admin';
  int get no => ben!['id'];
  List<List> get asamalar => (ben!['tanim']['asamalar'] as List).cast<List>();
  List<String> get pozisyonlar => (ben!['tanim']['pozisyonlar'] as List).cast<String>();
  // Yönetici pozisyonları sunucudan gelir. Eskiden yazılmış ad listede yoksa en üstte durur.
  Map<String, String> yoneticiSecenek([String? eski]) => {if ((eski ?? '').isNotEmpty) eski!: c(eski), for (final p in ben!['tanim']['yoneticiler'] ?? const []) '$p': c('$p')};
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
    tanitildi = await _oku('tanitim') == '1';
    sunucu.anahtar = await _oku('anahtar');
    if (sunucu.anahtar == null) return;
    _sorulacak = kilit = await _oku('kilit') == '1';
    // İnternet yoksa kayıtlı kişiyle açılır, ekranlar bağlanınca dolar.
    try { await kimim(); } on Hata catch (e) { final b = await _oku('ben'); if (e.kod == 0 && b != null) ben = jsonDecode(b); }
  }

  Future<void> kimim() async {
    ben = await sunucu.al('/ben');
    if (!tanitildi) unawaited(tanit());
    kisi = {'ad': ben!['ad'], 'eposta': ben!['eposta']};
    await Future.wait([_yaz('anahtar', sunucu.anahtar), _yaz('kisi', jsonEncode(kisi)), _yaz('ben', jsonEncode(ben))]);
  }

  // Ekranlar girişten sonra açılır, sayaç da o zaman başlar.
  void acildi() { kilitli = _sorulacak && ben != null; _sorulacak = false; notifyListeners(); say(); _sayac ??= Timer.periodic(const Duration(seconds: 15), (_) => say()); }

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

  Future<void> tanit() async { tanitildi = true; await _yaz('tanitim', '1'); }
  Future<void> kilitSec(bool v) async { kilit = v; await _yaz('kilit', v ? '1' : null); notifyListeners(); }
  void kilidiAc() { kilitli = false; _cikti = null; notifyListeners(); }
  // Uygulamadan bir dakikadan uzun çıkılırsa dönüşte yeniden sorulur
  void gorunum(AppLifecycleState d) {
    if (d == AppLifecycleState.paused) { _cikti ??= DateTime.now(); return; }
    if (d != AppLifecycleState.resumed || _cikti == null) return;
    final uzun = DateTime.now().difference(_cikti!).inSeconds >= 60;
    _cikti = null;
    if (kilit && uzun && ben != null && !kilitli) { kilitli = true; notifyListeners(); }
  }
  void fotoDegisti(String? f) { ben?['foto'] = f; _yaz('ben', jsonEncode(ben)); notifyListeners(); }
  Future<void> dilSec(String k) async { dil = k; await _yaz('dil', k); notifyListeners(); }
  Future<void> unut() async { kisi = null; await _yaz('kisi', null); }
  Future<void> cik() async { try { await sunucu.gonder('/cikis'); } catch (_) { /* oturum yine de kapanır */ } _kapat(); }
  void _kapat() {
    if (ben == null && sunucu.anahtar == null) return;
    ben = null; sunucu.anahtar = null; bildirim = mesaj = 0; yeni = null; _gorulen = null;
    _sayac?.cancel(); _sayac = null;
    kilit = kilitli = _sorulacak = false;
    _yaz('anahtar', null); _yaz('ben', null); _yaz('kilit', null);
    notifyListeners();
  }
}

final oturum = Oturum();
