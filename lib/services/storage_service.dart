import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models.dart';

class StorageService {
  StorageService._();

  static const FlutterSecureStorage _secure = FlutterSecureStorage();
  static SharedPreferences? _prefs;

  static const String credentialsKey = 'wifi_credentials';
  static const String pinSaltKey = 'wifi_pin_salt';
  static const String pinHashKey = 'wifi_pin_hash';
  static const String localeKey = 'locale';
  static const String themeKey = 'theme_mode';
  static const String routerIpKey = 'router_ip';
  static const String speedHistoryKey = 'speed_history';

  static Future<SharedPreferences> get prefs async =>
      _prefs ??= await SharedPreferences.getInstance();

  static Future<List<WifiCredential>> loadCredentials() async {
    try {
      final raw = await _secure.read(key: credentialsKey);
      if (raw == null || raw.isEmpty) return [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(WifiCredential.fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveCredentials(List<WifiCredential> credentials) async {
    final encoded = jsonEncode(credentials.map((e) => e.toJson()).toList());
    await _secure.write(key: credentialsKey, value: encoded);
  }

  static Future<void> clearCredentials() => _secure.delete(key: credentialsKey);

  static Future<String?> readSecure(String key) => _secure.read(key: key);

  static Future<void> writeSecure(String key, String value) =>
      _secure.write(key: key, value: value);

  static Future<void> deleteSecure(String key) => _secure.delete(key: key);

  static Future<String?> readPref(String key) async =>
      (await prefs).getString(key);

  static Future<void> writePref(String key, String value) async =>
      (await prefs).setString(key, value);

  static Future<bool> removePref(String key) async =>
      (await prefs).remove(key);

  static Future<List<SpeedResult>> loadSpeedHistory() async {
    final raw = await readPref(speedHistoryKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(SpeedResult.fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveSpeedHistory(List<SpeedResult> results) async {
    final trimmed = results.length > 20 ? results.sublist(0, 20) : results;
    await writePref(
      speedHistoryKey,
      jsonEncode(trimmed.map((e) => e.toJson()).toList()),
    );
  }
}
