// by-code yuEZ
import 'package:flutter/material.dart';

const gece = Color(0xFF212A25), geceAcik = Color(0xFF3B4A40), yesil = Color(0xFF526E58), orta = Color(0xFF98B69C), acik = Color(0xFFC2DBC5);
const soluk = Color(0xFFD5E5D8), buz = Color(0xFFE8EFE9), kum = Color(0xFFF6F3EC), bej = Color(0xFFECE4CF);
const sari = Color(0xFFFBEBC8), sariKoyu = Color(0xFF7A5200), altin = Color(0xFFF0B84A), kirmizi = Color(0xFFA83224), pembe = Color(0xFFFAE9E5);
const yazi = gece, yaziAcik = Color(0xFF465249), cizgi = Color(0xFFE4DFD3), koyuYesil = Color(0xFF3A5542);

// Sayfanın altına doğru koyulaşan dalgalar
const zeminDalga = [Color(0xFFE9EFE5), Color(0xFFDCE7DB), Color(0xFFC6DBC8), Color(0xFFAFCDB5)];
const dipRenk = Color(0xFFAFCDB5);

const kenar = 20.0; // ekranın iki yanındaki boşluk
const egri = Cubic(.32, .72, 0, 1);

TextStyle tip(double boy, [FontWeight kalin = FontWeight.w400, Color renk = yazi, double? satir]) =>
    TextStyle(fontFamily: 'Inter', fontSize: boy, fontWeight: kalin, color: renk, height: satir ?? (boy > 22 ? 1.18 : 1.35), letterSpacing: boy > 22 ? -boy * .025 : boy > 16 ? -boy * .012 : 0);
const w5 = FontWeight.w500, w6 = FontWeight.w600, w7 = FontWeight.w700;

const golge = [BoxShadow(color: Color(0x14212A25), blurRadius: 24, offset: Offset(0, 8))];
const golgeKoyu = [BoxShadow(color: Color(0x33212A25), blurRadius: 28, offset: Offset(0, 12))];

ThemeData tema() => ThemeData(
      useMaterial3: true,
      fontFamily: 'Inter',
      scaffoldBackgroundColor: kum,
      colorScheme: ColorScheme.fromSeed(seedColor: yesil, primary: yesil, surface: kum),
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      textSelectionTheme: const TextSelectionThemeData(cursorColor: yesil, selectionColor: acik, selectionHandleColor: yesil),
    );
