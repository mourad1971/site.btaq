import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DeviceGuardService {
  static const _kDeviceKey = 'btaq_unique_device_id';
  static String? _cachedId;
  static final ValueNotifier<String?> kickedReason = ValueNotifier<String?>(null);

  static Future<String> getDeviceId() async {
    if (_cachedId != null && _cachedId!.isNotEmpty) return _cachedId!;
    final prefs = await SharedPreferences.getInstance();
    var id = prefs.getString(_kDeviceKey);
    if (id == null || id.isEmpty) {
      final rnd = Random.secure();
      final hex = List.generate(12, (_) => rnd.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
      id = 'BTAQ-DEV-$hex';
      await prefs.setString(_kDeviceKey, id);
    }
    _cachedId = id;
    return id;
  }

  static void notifyKicked(String reason) {
    kickedReason.value = reason;
  }
}