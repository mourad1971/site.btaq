import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'api_client.dart';

class LiveMarketFeedService {
  static const _kStore = 'btaq_live_hub_v2';
  static const Map<String, double> defaultFx = {
    'USD': 1.0, 'TND': 0.32, 'MAD': 0.10, 'EGP': 0.02, 'JOD': 1.41,
    'SAR': 0.2666, 'AED': 0.2723, 'QAR': 0.2747, 'KWD': 3.25, 'ZAR': 0.055, 'XOF': 0.00165
  };

  static Future<Map<String, dynamic>> loadCached() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_kStore);
    if (raw != null) {
      try {
        final m = jsonDecode(raw);
        if (m is Map<String, dynamic>) return m;
      } catch (_) {}
    }
    return {'markets': <String, dynamic>{}, 'fx_rates': Map<String, dynamic>.from(defaultFx)};
  }

  static Future<Map<String, dynamic>> refreshAll() async {
    final state = await loadCached();
    final mk = Map<String, dynamic>.from(state['markets'] as Map? ?? {});
    final fx = Map<String, dynamic>.from(state['fx_rates'] as Map? ?? defaultFx);
    try {
      final r = await ApiClient.getRaw('/market/global-hub');
      if (r.statusCode == 200) {
        final b = jsonDecode(r.body);
        if (b is Map) {
          if (b['markets'] is Map) {
            (b['markets'] as Map).forEach((k, v) {
              if (v is Map && (v['last'] as num? ?? 0) > 0) {
                mk[k.toString()] = Map<String, dynamic>.from(v);
              }
            });
          }
          if (b['fx_rates'] is Map) {
            (b['fx_rates'] as Map).forEach((k, v) {
              if (v is Map && (v['rate_to_usd'] as num? ?? 0) > 0) {
                fx[k.toString()] = (v['rate_to_usd'] as num).toDouble();
              } else if (v is num && v > 0) {
                fx[k.toString()] = v.toDouble();
              }
            });
          }
        }
      }
    } catch (_) {}
    final out = {'markets': mk, 'fx_rates': fx};
    (await SharedPreferences.getInstance()).setString(_kStore, jsonEncode(out));
    return out;
  }
}
