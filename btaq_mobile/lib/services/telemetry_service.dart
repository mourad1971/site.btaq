import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'api_client.dart';

class TelemetryService {
  static final String sessionId = 'sess_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(99999)}';
  static Timer? _timer;
  static void startHeartbeat({String username = 'Invité', String role = 'visitor', String page = '/'}) {
    _timer?.cancel();
    sendPing(username: username, role: role, page: page);
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => sendPing(username: username, role: role, page: page));
  }
  static Future<void> sendPing({String username = 'Invité', String role = 'visitor', String page = '/'}) async {
    try {
      await ApiClient.postAny('/track/heartbeat', {'session_id': sessionId, 'username': username, 'role': role, 'page': page, 'platform': kIsWeb ? 'web' : 'mobile'});
    } catch (_) {}
  }
  static Future<void> trackDownload({String source = 'github_release', String platform = 'android_apk', String username = ''}) async {
    try { await ApiClient.postAny('/track/download', {'source': source, 'platform': platform, 'username': username}); } catch (_) {}
  }
}
