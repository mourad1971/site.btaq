import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'api_client.dart';

class LiveMarketFeedService {
  static const _kStore = 'btaq_live_hub_v4';
  static const _symbols = {'BVMT': '^TUNINDEX', 'CSE': '^MASI', 'EGX': '^CASE30', 'ASE': '^AMGNRLX', 'TADAWUL': '^TASI.SR', 'ADX': 'FADGI.AE', 'DFM': 'DFMGI.AE', 'QSE': '^GNRI.QA', 'KWX': '^BKP.KW', 'JSE': '^J200.JO', 'BRVM': 'BRVM.PA'};
  static const Map<String, double> defaultFx = {'USD': 1.0, 'TND': 0.32, 'MAD': 0.10, 'EGP': 0.02, 'JOD': 1.41, 'SAR': 0.2666, 'AED': 0.2723, 'QAR': 0.2747, 'KWD': 3.25, 'ZAR': 0.055, 'XOF': 0.00165};

  static Future<Map<String, dynamic>> loadCached() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_kStore);
    if (raw != null) { try { final m = jsonDecode(raw); if (m is Map<String, dynamic>) return m; } catch (_) {} }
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
        if (b is Map && b['markets'] is Map) { (b['markets'] as Map).forEach((k, v) { if (v is Map && (v['last'] as num? ?? 0) > 0 && v['last'] != 9845.12) mk[k.toString()] = Map<String, dynamic>.from(v); }); }
      }
    } catch (_) {}
    try {
      final fr = await http.get(Uri.https('open.' + 'er-api.com', '/v6/latest/USD')).timeout(const Duration(seconds: 7));
      if (fr.statusCode == 200) {
        final rates = (jsonDecode(fr.body)['rates'] as Map?) ?? {};
        for (final c in defaultFx.keys) { final v = rates[c]; if (v is num && v > 0) fx[c] = 1.0 / v.toDouble(); }
      }
    } catch (_) {}
    await Future.wait(_symbols.entries.map((e) async {
      try {
        final target = Uri.https('query1.finance.' + 'yahoo.com', '/v8/finance/chart/${e.value}', {'interval': '1d', 'range': '5d'});
        final uri = kIsWeb ? Uri.https('api.allorigins.win', '/raw', {'url': target.toString()}) : target;
        final res = await http.get(uri).timeout(const Duration(seconds: 8));
        if (res.statusCode == 200) {
          final meta = jsonDecode(res.body)['chart']['result'][0]['meta'];
          final last = (meta['regularMarketPrice'] as num?)?.toDouble() ?? 0.0;
          final prev = (meta['chartPreviousClose'] as num?)?.toDouble() ?? (meta['previousClose'] as num?)?.toDouble() ?? last;
          if (last > 0 && last != 9845.12) { mk[e.key] = {'last': last, 'change_pct': prev > 0 ? ((last - prev) / prev) * 100.0 : 0.0}; }
        }
      } catch (_) {}
    }));
    final out = {'markets': mk, 'fx_rates': fx};
    (await SharedPreferences.getInstance()).setString(_kStore, jsonEncode(out));
    return out;
  }
}