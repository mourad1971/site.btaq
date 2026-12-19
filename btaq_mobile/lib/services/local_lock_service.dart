import 'package:shared_preferences/shared_preferences.dart';

class LocalLockService {
  static const _kPin = 'btaq_local_pin', _kBio = 'btaq_local_bio';
  static Future<String> getPin() async => (await SharedPreferences.getInstance()).getString(_kPin) ?? '';
  static Future<bool> isBioEnabled() async => (await SharedPreferences.getInstance()).getBool(_kBio) ?? false;
  static Future<bool> isEnabled() async => (await getPin()).isNotEmpty || await isBioEnabled();
  static Future<void> saveConfig({required String pin, required bool bio}) async {
    final p = await SharedPreferences.getInstance();
    if (pin.trim().isEmpty) { await p.remove(_kPin); } else { await p.setString(_kPin, pin.trim()); }
    await p.setBool(_kBio, bio);
  }
}