import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LocalLockService {
  static const _kPin = 'btaq_local_pin_hash', _kLegacy = 'btaq_local_pin', _kBio = 'btaq_local_bio';
  static const _kFails = 'btaq_pin_fails', _kLockUntil = 'btaq_pin_lock_until';

  static String _hash(String pin) {
    final bytes = utf8.encode('BTAQ_SALT_2026:${pin.trim()}');
    int h1 = 0x811c9dc5, h2 = 0x01000193;
    for (final b in bytes) { h1 = ((h1 ^ b) * 0x01000193) & 0xFFFFFFFF; h2 = ((h2 + b) * 0x85ebca6b) & 0xFFFFFFFF; }
    return '${h1.toRadixString(16).padLeft(8, '0')}${h2.toRadixString(16).padLeft(8, '0')}';
  }

  static Future<String> getPin() async {
    final p = await SharedPreferences.getInstance();
    final legacy = p.getString(_kLegacy) ?? '';
    if (legacy.isNotEmpty) { await p.setString(_kPin, _hash(legacy)); await p.remove(_kLegacy); }
    return p.getString(_kPin) ?? '';
  }

  static Future<bool> isBioEnabled() async => (await SharedPreferences.getInstance()).getBool(_kBio) ?? false;
  static Future<bool> isEnabled() async => (await getPin()).isNotEmpty || await isBioEnabled();
  static Future<int> remainingLockSeconds() async {
    final rem = ((await SharedPreferences.getInstance()).getInt(_kLockUntil) ?? 0) - DateTime.now().millisecondsSinceEpoch;
    return rem > 0 ? (rem / 1000).ceil() : 0;
  }

  static Future<bool> verifyPin(String input) async {
    if (await remainingLockSeconds() > 0) return false;
    final p = await SharedPreferences.getInstance();
    final stored = await getPin();
    if (stored.isNotEmpty && _hash(input) == stored) { await p.setInt(_kFails, 0); return true; }
    final fails = (p.getInt(_kFails) ?? 0) + 1;
    await p.setInt(_kFails, fails);
    if (fails >= 5) { await p.setInt(_kLockUntil, DateTime.now().add(const Duration(seconds: 60)).millisecondsSinceEpoch); await p.setInt(_kFails, 0); }
    return false;
  }

  static Future<void> saveConfig({required String pin, required bool bio}) async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_kLegacy);
    if (pin.trim().isEmpty) { await p.remove(_kPin); } else { await p.setString(_kPin, _hash(pin)); }
    await p.setBool(_kBio, bio);
  }
}