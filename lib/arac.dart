// by-code yuEZ
// Dil, tarih ve küçük yardımcılar. Türkçe metin anahtardır, öbür diller lib/veri içindedir.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show FocusManager;
import 'veri/adlar.dart';
import 'veri/dil_de.dart' as de;
import 'veri/dil_en.dart' as en;
import 'veri/dil_pl.dart' as pl;
import 'veri/dil_ru.dart' as ru;
import 'veri/dil_ek.dart';

typedef J = Map<String, dynamic>;

const diller = {'tr': 'Türkçe', 'en': 'English', 'ru': 'Русский', 'de': 'Deutsch', 'pl': 'Polski'};
const _sozluk = {'en': en.sozluk, 'ru': ru.sozluk, 'de': de.sozluk, 'pl': pl.sozluk};
String dil = 'tr';

String c(String metin, [Map<String, Object?> deger = const {}]) {
  final sira = const ['en', 'ru', 'de', 'pl'].indexOf(dil);
  final s = sira < 0 ? metin : ek[metin]?[sira] ?? _sozluk[dil]![metin] ?? metin;
  return deger.isEmpty ? s : s.replaceAllMapped(RegExp(r'\{(\w+)\}'), (m) => '${deger[m[1]] ?? ''}');
}

DateTime? tarih(dynamic v) => v == null || v == '' ? null : DateTime.tryParse('$v')?.toLocal();
String _iki(int n) => '$n'.padLeft(2, '0');
String gunAy(dynamic v) => v is DateTime ? '${v.day} ${ayAd[dil]![v.month - 1]}' : tarih(v) == null ? '' : gunAy(tarih(v));
String gun(dynamic v) { final t = v is DateTime ? v : tarih(v); return t == null ? '' : '${gunAy(t)} ${t.year}'; }
String saat(dynamic v) { final t = v is DateTime ? v : tarih(v); return t == null ? '' : '${_iki(t.hour)}:${_iki(t.minute)}'; }
String gunSaat(dynamic v) => v == null || v == '' ? '' : '${gunAy(v)}, ${saat(v)}';
String uzunGun(DateTime t) => '${t.day} ${ayUzunAd[dil]![t.month - 1]} ${gunUzunAd[dil]![t.weekday - 1]}';
String iso(DateTime t) => '${t.year}-${_iki(t.month)}-${_iki(t.day)}';
bool ayniGun(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;
// Bugünse saat, değilse gün
String zaman(dynamic v) { final t = tarih(v); return t == null ? '' : ayniGun(t, DateTime.now()) ? saat(t) : gunAy(t); }
int kacGun(dynamic v) { final t = tarih(v), b = DateTime.now(); return t == null ? 0 : DateTime.utc(b.year, b.month, b.day).difference(DateTime.utc(t.year, t.month, t.day)).inDays; }

String ulke(String k) => ulkeAd[dil]![k] ?? k;
String dilAdlari(String s) => s.split(',').map((k) => dilAd[dil]![k.trim().toLowerCase()] ?? k.trim()).join(', ');
const _ulkeler = ['AZ', 'BD', 'BY', 'CM', 'DE', 'EG', 'ET', 'GE', 'GH', 'ID', 'IN', 'KE', 'KG', 'KZ', 'LK', 'MA', 'MD', 'MM', 'NG', 'NL', 'NP', 'PH', 'PK', 'PL', 'RU', 'RW', 'SN', 'TH', 'TJ', 'TM', 'TN', 'TR', 'TZ', 'UA', 'UG', 'UZ', 'VN'];
Map<String, String> ulkeSecenek() => Map.fromEntries([for (final k in _ulkeler) MapEntry(k, ulke(k))]..sort((a, b) => sade(a.value).compareTo(sade(b.value))));

String sade(String s) {
  const eski = 'çğıiöşüâîûÇĞIİÖŞÜ', yeni = 'cgiiosuaiucgiiosu';
  return s.split('').map((h) { final i = eski.indexOf(h); return i < 0 ? h.toLowerCase() : yeni[i]; }).join();
}
String buyuk(String s) => dil == 'tr' ? s.replaceAll('i', 'İ').toUpperCase() : s.toUpperCase();
String bas(String ad) => buyuk(ad.trim().split(RegExp(r'\s+')).where((s) => s.isNotEmpty).take(2).map((s) => s.substring(0, 1)).join());

void titre() => HapticFeedback.selectionClick();

// Klavyeyi kapatır. Yeni ekran açılmadan önce çağrılır, yoksa dönüşte klavye kendiliğinden geri gelir.
void odakBirak() => FocusManager.instance.primaryFocus?.unfocus();
