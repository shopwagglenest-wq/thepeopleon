// by-code yuEZ
// Telefonun kendi yüz tanıması. Yüz bilgisi telefondan çıkmaz, uygulama yalnız sonucu öğrenir.
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'arac.dart';

class Biyo {
  static final _a = LocalAuthentication();
  // Yüz tanıması olmayan telefonda bu seçenek hiç gösterilmez
  static Future<bool> hazir() async {
    try {
      final l = await _a.getAvailableBiometrics();
      return Platform.isIOS ? l.contains(BiometricType.face) : l.isNotEmpty && await const MethodChannel('peopleon').invokeMethod<bool>('yuz') == true;
    } catch (_) { return false; }
  }
  // Yüz okunamazsa telefon kendi ekran şifresini sorar
  static Future<bool> sor() async { try { return await _a.authenticate(localizedReason: c('Hesabınızı açmak için yüzünüzü okutun.'), persistAcrossBackgrounding: true); } catch (_) { return false; } }
}
