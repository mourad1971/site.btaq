import 'main_shell.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/api_client.dart';
import 'exchange_vitrine_screen.dart';

class GlobalVitrineScreen extends StatefulWidget {
  const GlobalVitrineScreen({super.key});
  @override
  State<GlobalVitrineScreen> createState() => _GlobalVitrineScreenState();
}

class _GlobalVitrineScreenState extends State<GlobalVitrineScreen> {
  Map<String, dynamic> _markets = {}, _fx = {};
  String _defaultEx = 'BVMT', _dispCurr = 'TND';
  bool _loading = true;
  String? _err;

  @override
  void initState() { super.initState(); _defaultEx = ApiClient.selectedExchange; _load(); }

  Future<void> _load() async {
    setState(() { _loading = true; _err = null; });
    try {
      final res = await ApiClient.getRaw('/market/global-hub');
      final data = jsonDecode(res.body);
      if (mounted) setState(() { _markets = Map<String, dynamic>.from(data['markets'] ?? {}); _fx = Map<String, dynamic>.from(data['fx_rates'] ?? {}); _loading = false; });
    } catch (e) { if (mounted) setState(() { _err = '$e'; _loading = false; }); }
  }

  double _convert(double val, String from) {
    final rF = (_fx[from]?['rate_to_usd'] as num?)?.toDouble() ?? 1.0;
    final rT = (_fx[_dispCurr]?['rate_to_usd'] as num?)?.toDouble() ?? 1.0;
    return rT == 0 ? val : (val * rF) / rT;
  }

  Future<void> _setDefault(String code) async {
    setState(() => _defaultEx = code);
    await ApiClient.setExchange(code);
    try { await ApiClient.patchRaw('/auth/preferences', {'user_id': 1, 'default_exchange': code}); } catch (_) {}
  }
  @override
  Widget build(BuildContext context) {
    final isEn = ApiClient.selectedLang == 'en';
    const order = ['BVMT', 'TADAWUL', 'ADX', 'DFM'];
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(padding: const EdgeInsets.all(14), children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF0A192F), Color(0xFF1E3A5F)]), borderRadius: BorderRadius.circular(14)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(isEn ? 'BTAQ.AI GLOBAL MARKETS HUB' : 'VITRINE GLOBALE MULTI-MARCHÉS', style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold, fontSize: 13))),
                SegmentedButton<String>(
                  segments: const [ButtonSegment(value: 'fr', label: Text('FR')), ButtonSegment(value: 'en', label: Text('EN'))],
                  selected: {ApiClient.selectedLang},
                  onSelectionChanged: (s) async { await ApiClient.setLang(s.first); setState(() {}); },
                ),
              ]),
              const SizedBox(height: 8),
              Row(children: [
                Text(isEn ? 'Currency: ' : 'Devise : ', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                DropdownButton<String>(
                  value: _dispCurr, dropdownColor: const Color(0xFF0A192F), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                  items: ['TND', 'USD', 'SAR', 'AED'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) { if (v != null) setState(() => _dispCurr = v); },
                ),
              ]),
            ]),
          ),
          const SizedBox(height: 12),
          if (_loading) const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator())),
          if (_err != null) Text(_err!, style: const TextStyle(color: Colors.red)),
          ...order.where((k) => _markets.containsKey(k)).map((code) {
            final m = Map<String, dynamic>.from(_markets[code]);
            final name = '${m['name'] ?? code}', idx = '${m['index'] ?? ''}', curr = '${m['currency'] ?? 'USD'}';
            final last = (m['last'] as num?)?.toDouble() ?? 0.0, chg = (m['change_pct'] as num?)?.toDouble() ?? 0.0;
            final open = m['status'] == 'OPEN', isDef = _defaultEx == code;
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              child: ListTile(
                onTap: () async {
                  await ApiClient.setExchange(code);
                  if (!context.mounted) return;
                  if (MainShell.onOpenExchange != null) { MainShell.onOpenExchange!(code, name); } else { Navigator.push(context, MaterialPageRoute(builder: (_) => ExchangeVitrineScreen(exchangeCode: code, exchangeName: name))); }
                },
                title: Text('$name ($code)', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0A192F))),
                subtitle: Text('$idx : ${last.toStringAsFixed(2)} $curr (${chg >= 0 ? '+' : ''}${chg.toStringAsFixed(2)}%) • ≈ ${_convert(last, curr).toStringAsFixed(2)} $_dispCurr\n${open ? (isEn ? 'OPEN' : 'OUVERT') : (isEn ? 'CLOSED' : 'FERMÉ')}'),
                trailing: IconButton(
                  icon: Icon(isDef ? Icons.star : Icons.star_border, color: isDef ? const Color(0xFFD4AF37) : Colors.grey),
                  onPressed: () => _setDefault(code),
                ),
              ),
            );
          }),
        ]),
      ),
    );
  }
}
