import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../models.dart';
import '../services/storage_service.dart';

class AppState extends ChangeNotifier {
  static AppState of(BuildContext context) => AppScope.of(context);

  Locale _locale = const Locale('en');
  ThemeMode _themeMode = ThemeMode.system;
  String _routerIp = '';
  bool _pinEnabled = false;
  bool _passwordsUnlocked = false;
  List<WifiCredential> _credentials = [];
  List<SpeedResult> _speedHistory = [];

  Locale get locale => _locale;
  ThemeMode get themeMode => _themeMode;
  String get routerIp => _routerIp;
  bool get pinEnabled => _pinEnabled;
  bool get passwordsUnlocked => _passwordsUnlocked;
  List<WifiCredential> get credentials => List.unmodifiable(_credentials);
  List<SpeedResult> get speedHistory => List.unmodifiable(_speedHistory);
  bool get isBn => _locale.languageCode == 'bn';

  Future<void> load() async {
    try {
      final prefs = await StorageService.prefs;
      _locale = Locale(prefs.getString(StorageService.localeKey) ?? 'en');
      _themeMode = switch (prefs.getString(StorageService.themeKey)) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };
      _routerIp = prefs.getString(StorageService.routerIpKey) ?? '';
      _speedHistory = await StorageService.loadSpeedHistory();
      _credentials = await StorageService.loadCredentials();
      _pinEnabled = await StorageService.readSecure(StorageService.pinHashKey) !=
          null;
    } catch (_) {
      // Keep defaults if storage is unavailable.
    } finally {
      notifyListeners();
    }
  }

  void setLocale(Locale locale) {
    _locale = locale;
    StorageService.writePref(StorageService.localeKey, locale.languageCode);
    notifyListeners();
  }

  void toggleLocale() => setLocale(isBn ? const Locale('en') : const Locale('bn'));

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    StorageService.writePref(StorageService.themeKey, mode.name);
    notifyListeners();
  }

  void cycleThemeMode() {
    _themeMode = switch (_themeMode) {
      ThemeMode.system => ThemeMode.light,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
    };
    setThemeMode(_themeMode);
  }

  Future<void> setRouterIp(String value) async {
    _routerIp = value.trim();
    await StorageService.writePref(StorageService.routerIpKey, _routerIp);
    notifyListeners();
  }

  Future<bool> setPin(String pin) async {
    if (pin.length < 4) return false;
    final salt = _randomHex(16);
    final hash = _hashPin(salt, pin);
    await StorageService.writeSecure(StorageService.pinSaltKey, salt);
    await StorageService.writeSecure(StorageService.pinHashKey, hash);
    _pinEnabled = true;
    _passwordsUnlocked = false;
    notifyListeners();
    return true;
  }

  Future<bool> verifyPin(String pin) async {
    final salt = await StorageService.readSecure(StorageService.pinSaltKey);
    final hash = await StorageService.readSecure(StorageService.pinHashKey);
    if (salt == null || hash == null) return false;
    final ok = _hashPin(salt, pin) == hash;
    if (ok) {
      _passwordsUnlocked = true;
      notifyListeners();
    }
    return ok;
  }

  Future<void> removePin() async {
    await StorageService.deleteSecure(StorageService.pinSaltKey);
    await StorageService.deleteSecure(StorageService.pinHashKey);
    _pinEnabled = false;
    _passwordsUnlocked = false;
    notifyListeners();
  }

  void unlockPasswords() {
    _passwordsUnlocked = true;
    notifyListeners();
  }

  void lockPasswords() {
    _passwordsUnlocked = false;
    notifyListeners();
  }

  Future<void> addCredential(WifiCredential credential) async {
    _credentials = [..._credentials, credential]
      ..sort((a, b) => a.ssid.toLowerCase().compareTo(b.ssid.toLowerCase()));
    await StorageService.saveCredentials(_credentials);
    notifyListeners();
  }

  Future<void> updateCredential(WifiCredential credential) async {
    _credentials = _credentials
        .map((item) => item.id == credential.id ? credential : item)
        .toList();
    await StorageService.saveCredentials(_credentials);
    notifyListeners();
  }

  Future<void> deleteCredential(String id) async {
    _credentials = _credentials.where((item) => item.id != id).toList();
    await StorageService.saveCredentials(_credentials);
    notifyListeners();
  }

  List<WifiCredential> searchCredentials(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return credentials;
    return _credentials
        .where((item) =>
            item.ssid.toLowerCase().contains(q) ||
            item.category.toLowerCase().contains(q))
        .toList();
  }

  Future<void> addSpeedResult(SpeedResult result) async {
    _speedHistory = [result, ..._speedHistory];
    await StorageService.saveSpeedHistory(_speedHistory);
    notifyListeners();
  }

  Future<void> clearSpeedHistory() async {
    _speedHistory = [];
    await StorageService.saveSpeedHistory(_speedHistory);
    notifyListeners();
  }

  Future<void> clearCredentials() async {
    _credentials = [];
    await StorageService.clearCredentials();
    notifyListeners();
  }

  String _hashPin(String salt, String pin) => sha256
      .convert(utf8.encode('$salt:$pin'))
      .toString();

  String _randomHex(int bytes) {
    final random = Random.secure();
    final values = List<int>.generate(bytes, (_) => random.nextInt(256));
    return values.map((v) => v.toRadixString(16).padLeft(2, '0')).join();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({
    super.key,
    required AppState notifier,
    required super.child,
  }) : super(notifier: notifier);

  static AppState of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found');
    return scope!.notifier!;
  }
}

extension TrContext on BuildContext {
  String tr(String english, String bangla) {
    final state = AppState.of(this);
    return state.isBn ? bangla : english;
  }
}
