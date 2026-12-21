import 'package:flutter/foundation.dart';
import 'device_guard_service.dart';
import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class LoginResult {
  final bool ok;
  final String? error;
  const LoginResult.success() : ok = true, error = null;
  const LoginResult.failure(this.error) : ok = false;
}

class ApiClient {
  static String get baseUrl => kDebugMode ? 'http://127.0.0.1:8003' : 'https://btaq-api.onrender.com';
  static const String _tokenKey = 'auth_token';

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<void> setToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  static String selectedExchange = 'BVMT';
  static String selectedLang = 'fr';
  static String displayCurrency = 'TND';

  static Future<void> setExchange(String ex) async {
    selectedExchange = ex.toUpperCase();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_exchange', selectedExchange);
  }

  static Future<void> setLang(String lang) async {
    selectedLang = (lang == 'en') ? 'en' : 'fr';
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_lang', selectedLang);
  }

  static Future<Map<String, String>> _headers() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'X-Exchange': selectedExchange,
      'Accept-Language': selectedLang,
      'X-Device-Id': await DeviceGuardService.getDeviceId(),
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  static Future<http.Response> patchRaw(String path, Map<String, dynamic> body) async {
    final uri = Uri.parse('$baseUrl$path');
    return await http.patch(uri, headers: await _headers(), body: jsonEncode(body));
  }

  static Future<http.Response> getRaw(String path) async {
    final uri = Uri.parse('$baseUrl$path');
    return await http.get(uri, headers: await _headers()).timeout(const Duration(seconds: 60), onTimeout: () => http.Response('{"detail":"Timeout"}', 504));
  }

  static Future<http.Response> postRaw(String path, [Map<String, dynamic>? body]) async {
    final uri = Uri.parse('$baseUrl$path');
    return await http.post(
      uri,
      headers: await _headers(),
      body: body != null ? jsonEncode(body) : null,
    ).timeout(const Duration(seconds: 60), onTimeout: () => http.Response('{"detail":"Timeout"}', 504)).timeout(const Duration(seconds: 60));
  }

  static Future<dynamic> getAny(String path) async {
    final response = await getRaw(path);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return response.body.isNotEmpty ? jsonDecode(response.body) : null;
    }
    if (response.statusCode == 401) {
      await clearToken();
      DeviceGuardService.notifyKicked('Session fermée : compte connecté sur un autre appareil.');
    }
    throw Exception('GET $path (${response.statusCode}): ${response.body}');
  }

  static Future<dynamic> postAny(String path, [Map<String, dynamic>? body]) async {
    final response = await postRaw(path, body);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return response.body.isNotEmpty ? jsonDecode(response.body) : null;
    }
    throw Exception('POST $path (${response.statusCode}): ${response.body}');
  }

  // --- Authentification & Profil ---

  static Future<LoginResult> login(String username, String password) async {
    try {
      final r = await postRaw('/auth/login', {'username': username, 'email': username, 'password': password, 'device_id': await DeviceGuardService.getDeviceId()});
      if (r.statusCode >= 200 && r.statusCode < 300) {
        final data = jsonDecode(r.body);
        final token = data['access_token'] ?? data['token'];
        if (token != null) await setToken(token.toString());
        if (data is Map && data['user'] is Map) {
          final sp = await SharedPreferences.getInstance();
          await sp.setString('btaq_cached_user', jsonEncode(data['user']));
        }
        return const LoginResult.success();
      }
      String detail = 'Erreur ${r.statusCode}';
      try { detail = (jsonDecode(r.body)['detail'] ?? detail).toString(); } catch (_) {}
      if (r.statusCode == 401) return const LoginResult.failure('Identifiant ou mot de passe incorrect');
      if (r.statusCode == 403) return LoginResult.failure('Acc\u00e8s refus\u00e9 : $detail');
      if (r.statusCode >= 500) return LoginResult.failure('Serveur indisponible (${r.statusCode}), r\u00e9essayez');
      return LoginResult.failure(detail);
    } on TimeoutException {
      return const LoginResult.failure('Le serveur met trop de temps \u00e0 r\u00e9pondre (r\u00e9veil en cours), r\u00e9essayez');
    } catch (e) {
      if (e.toString().contains('SocketException')) return const LoginResult.failure('Pas de connexion r\u00e9seau');
      return LoginResult.failure('Erreur r\u00e9seau : $e');
    }
  }

  static Future<Map<String, dynamic>> sendOtp(Map<String, dynamic> body) async {
    final res = await postRaw('/auth/otp/send', body);
    final data = res.body.isNotEmpty ? Map<String, dynamic>.from(jsonDecode(res.body)) : <String, dynamic>{};
    if (res.statusCode >= 300) {
      return {'ok': false, 'message': (data['detail'] ?? data['message'] ?? 'Erreur envoi OTP').toString()};
    }
    return data;
  }

  static Future<String?> register(Map<String, dynamic> body) async {
    try {
      final res = await postRaw('/auth/register', {...body, 'device_id': await DeviceGuardService.getDeviceId()});
      final data = res.body.isNotEmpty ? jsonDecode(res.body) : {};
      if (res.statusCode >= 200 && res.statusCode < 300) {
        final token = data['access_token'] ?? data['token'];
        if (token != null) await setToken(token.toString());
        if (data is Map && data['user'] is Map) {
          final sp = await SharedPreferences.getInstance();
          await sp.setString('btaq_cached_user', jsonEncode(data['user']));
        }
        return null;
      }
      return (data['detail'] ?? data['message'] ?? 'Erreur lors de l\'inscription').toString();
    } catch (e) {
      return e.toString();
    }
  }

  static Future<String?> resetPassword(String identifier, String newPassword, {String otpCode = '', String otpTarget = ''}) async {
    try {
      final res = await postRaw('/auth/reset-password', {
        'identifier': identifier,
        'new_password': newPassword,
        'otp_code': otpCode,
        'otp_target': otpTarget,
      });
      if (res.statusCode >= 200 && res.statusCode < 300) {
        return null;
      }
      final data = res.body.isNotEmpty ? jsonDecode(res.body) : {};
      return (data['detail'] ?? data['message'] ?? 'Erreur lors de la r\u00e9initialisation').toString();
    } catch (e) {
      return e.toString();
    }
  }

    static Future<Map<String, dynamic>> getAuthMe() async {
    Map<String, dynamic> raw = {};
    for (final ep in ['/auth/profile', '/auth/me']) {
      try {
        final r = await getAny(ep);
        if (r is Map && r.isNotEmpty) { raw = Map<String, dynamic>.from(r); break; }
      } catch (_) {}
    }
    if (raw.isEmpty) {
      final sp = await SharedPreferences.getInstance();
      final s = sp.getString('btaq_cached_user');
      if (s != null && s.isNotEmpty) raw = {'user': jsonDecode(s)};
    }
    if (!raw.containsKey('user') && raw.isNotEmpty) raw = {'user': raw};
    final u = Map<String, dynamic>.from(raw['user'] ?? {});
    if ((u['referral_code'] ?? '').toString().isEmpty && u['id'] != null) {
      u['referral_code'] = 'BTAQ-${u['id'].toString().padLeft(4, '0')}';
    }
    raw['user'] = u;
    return raw;
  }

  static Future<http.Response> updateProfile(Map<String, dynamic> body) async {
    return await postRaw('/auth/profile', body);
  }

  static Future<Map<String, dynamic>> getAlertes([Map<String, dynamic>? body]) async {
    final res = body != null ? await postAny('/alerts', body) : await getAny('/alerts');
    return Map<String, dynamic>.from(res is Map ? res : {'alerts': res ?? []});
  }

  // --- Marché & Titres ---

  static Future<List<dynamic>> getTitres() async {
    final res = await getAny('/market/instruments');
    if (res is List) return res;
    if (res is Map) return (res['titres'] ?? res['instruments'] ?? res['items'] ?? []) as List<dynamic>;
    return [];
  }

  static Future<Map<String, dynamic>> getOrderbook() async {
    final res = await getAny('/market/orderbook?exchange=$selectedExchange');
    return Map<String, dynamic>.from(res ?? {});
  }

  static Future<Map<String, dynamic>> getProjection(String ticker, {dynamic horizon}) async {
    final query = '?exchange=$selectedExchange' + (horizon != null ? '&horizon=$horizon' : '');
    final res = await getAny('/titres/$ticker/projection$query');
    return Map<String, dynamic>.from(res ?? {});
  }

  // --- Portefeuille & Ordres ---

  static Future<Map<String, dynamic>> getPortefeuille() async { if (await getToken() == null) return {};
    final res = await getAny('/portefeuille');
    return Map<String, dynamic>.from(res ?? {});
  }

  static Future<Map<String, dynamic>> simulerOrdre(Map<String, dynamic> body) async {
    final res = await postAny('/simulate', body);
    return Map<String, dynamic>.from(res ?? {});
  }

  static Future<http.Response> passerOrdre(Map<String, dynamic> body) async {
    return await postRaw('/real-portfolio/passer-ordre', body);
  }

  static Future<http.Response> mouvementCaisse(Map<String, dynamic> body) async {
    return await postRaw('/real-portfolio/mouvement-caisse', body);
  }

  // --- Forum & Requests ---

  static Future<Map<String, dynamic>> getForumPosts({int limit = 30}) async {
    final res = await getAny('/forum/posts?limit=$limit');
    return Map<String, dynamic>.from(res is Map ? res : {'posts': res ?? []});
  }

  static Future<Map<String, dynamic>> createForumPost(Map<String, dynamic> body) async {
    final res = await postAny('/forum/posts', body);
    return Map<String, dynamic>.from(res ?? {});
  }

  static Future<Map<String, dynamic>> submitRequest(Map<String, dynamic> body) async {
    final res = await postAny('/support/requests', body);
    return Map<String, dynamic>.from(res ?? {});
  }
  static Future<Map<String, dynamic>> redeemReferral() async {
    final res = await postAny('/auth/referral/redeem', {});
    return Map<String, dynamic>.from(res ?? {});
  }
}