import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppLockService {
  static bool isSessionUnlocked = false;
  static DateTime? _pausedAt;

  static String _hash(String pin) => sha256.convert(utf8.encode('BTAQ_SALT_2026:$pin')).toString();

  static Future<bool> isEnabled() async => (await SharedPreferences.getInstance()).getBool('lock_enabled') ?? false;
  static Future<bool> isBioEnabled() async => (await SharedPreferences.getInstance()).getBool('lock_bio') ?? false;

  static Future<void> setPin(String pin, {bool bio = false}) async {
    final p = await SharedPreferences.getInstance();
    await p.setString('lock_pin_hash', _hash(pin));
    await p.setBool('lock_enabled', true);
    await p.setBool('lock_bio', bio);
    await p.setInt('lock_fails', 0);
    isSessionUnlocked = true;
  }

  static Future<void> disable() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('lock_enabled', false);
    await p.setBool('lock_bio', false);
    await p.remove('lock_pin_hash');
    isSessionUnlocked = true;
  }

  static Future<int> remainingCooldownSec() async {
    final p = await SharedPreferences.getInstance();
    final until = p.getInt('lock_until_ms') ?? 0;
    final diff = until - DateTime.now().millisecondsSinceEpoch;
    return diff > 0 ? (diff / 1000).ceil() : 0;
  }

  static Future<bool> verifyPin(String pin) async {
    if (await remainingCooldownSec() > 0) return false;
    final p = await SharedPreferences.getInstance();
    final saved = p.getString('lock_pin_hash') ?? '';
    if (saved.isNotEmpty && saved == _hash(pin)) {
      await p.setInt('lock_fails', 0);
      isSessionUnlocked = true;
      return true;
    }
    final fails = (p.getInt('lock_fails') ?? 0) + 1;
    await p.setInt('lock_fails', fails);
    if (fails >= 5) {
      await p.setInt('lock_until_ms', DateTime.now().add(const Duration(seconds: 30)).millisecondsSinceEpoch);
      await p.setInt('lock_fails', 0);
    }
    return false;
  }

  static Future<bool> authenticateBio(String reason) async {
    if (kIsWeb) return false;
    try {
      final auth = LocalAuthentication();
      if (!await auth.canCheckBiometrics && !await auth.isDeviceSupported()) return false;
      final ok = await auth.authenticate(localizedReason: reason);
      if (ok) isSessionUnlocked = true;
      return ok;
    } catch (_) { return false; }
  }

  static void onPaused() => _pausedAt = DateTime.now();
  static void onResumed() {
    if (_pausedAt != null && DateTime.now().difference(_pausedAt!).inSeconds >= 30) isSessionUnlocked = false;
  }
}
