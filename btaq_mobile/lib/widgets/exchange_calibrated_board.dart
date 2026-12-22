import 'package:flutter/material.dart';
import '../data/exchange_calibration_local.dart';
import '../services/api_client.dart';

class ExchangeCalibratedBoard extends StatefulWidget {
  final String exchangeCode, currency;
  const ExchangeCalibratedBoard({super.key, required this.exchangeCode, required this.currency});
  @override
  State<ExchangeCalibratedBoard> createState() => _ExchangeCalibratedBoardState();
}

class _ExchangeCalibratedBoardState extends State<ExchangeCalibratedBoard> {
  late Map<String, dynamic> _prof;
  late List<Map<String, dynamic>> _rows;
  late double _feePct;

  @override
  void initState() { super.initState(); _initBoard(); }
  @override
  void didUpdateWidget(covariant ExchangeCalibratedBoard old) { super.didUpdateWidget(old); if (old.exchangeCode != widget.exchangeCode) _initBoard(); }

  Future<void> _initBoard() async {
    final cd = widget.exchangeCode.toUpperCase();
    _prof = Map<String, dynamic>.from(ExchangeCalibLocal.profiles[cd] ?? ExchangeCalibLocal.profiles['BVMT']!);
    _rows = (ExchangeCalibLocal.seeds[cd] ?? []).map((e) => Map<String, dynamic>.from(e)).toList();
    _feePct = (_prof['fee'] as num).toDouble();
    setState(() {});
    try {
      final res = await ApiClient.getAny('/market/exchange/$cd');
      if (res is Map && res['equities'] is List && (res['equities'] as List).isNotEmpty && mounted) {
        final byT = {for (final e in (res['equities'] as List)) '${e['ticker']}'.toUpperCase(): Map<String, dynamic>.from(e)}; setState(() => _rows = _rows.map((r) { final tk = '${r['ticker']}'.toUpperCase(); final alt = tk == 'ATTIJARI' ? 'TJARI' : (tk == 'TJARI' ? 'ATTIJARI' : tk); final m = byT[tk] ?? byT[alt]; return m != null ? {...r, 'last': m['last'] ?? r['last'], 'change_pct': m['change_pct'] ?? r['change_pct'], 'liq': m['liq'] ?? m['calibration'] ?? r['liq']} : r; }).toList());
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final dec = (_prof['dec'] as num?)?.toInt() ?? 2;
    final f = _feePct / 100.0;
    final be = (((1 + f) / (1 - f)) - 1) * 100.0;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: const BorderSide(color: Color(0xFFD4AF37), width: 0.7)),
      child: Padding(padding: const EdgeInsets.all(10), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.tune, size: 16, color: Color(0xFF0A192F)),
          const SizedBox(width: 6),
          Expanded(child: Text('PROFONDEUR & CALIBRAGE • ${_prof['regime']}', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF0A192F)))),
        ]),
        const SizedBox(height: 6),
        Wrap(spacing: 6, runSpacing: 4, children: [
          _chip('Seuils: ${_prof['down']}% / +${_prof['up']}%'),
          _chip('Mode: ${_prof['exec']}'),
          _chip('Taxe Div: ${_prof['divTax']}%'),
        ]),
        const SizedBox(height: 6),
        Row(children: [
          Expanded(child: Text('Courtage négociable: ${_feePct.toStringAsFixed(2)}%  (Seuil A/R: +${be.toStringAsFixed(2)}%)', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF0A192F)))),
          SizedBox(width: 105, height: 22, child: Slider(value: _feePct.clamp(0.05, 1.50), min: 0.05, max: 1.50, activeColor: const Color(0xFFD4AF37), onChanged: (v) => setState(() => _feePct = v))),
        ]),
        const Divider(height: 12),
        ..._rows.take(5).map((r) {
          final px = (r['last'] as num?)?.toDouble() ?? 0.0;
          final chg = (r['change_pct'] as num?)?.toDouble() ?? 0.0;
          final liq = (((r['liq'] ?? r['calibration']?['liquidity_score']) as num?)?.toDouble() ?? 0.85) * 100;
          return Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: Row(children: [
            SizedBox(width: 62, child: Text('${r['ticker']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5, color: Color(0xFF0A192F)))),
            Expanded(child: Text('${r['name']}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: Colors.black87))),
            Text('Liq ${liq.toStringAsFixed(0)}%  ', style: const TextStyle(fontSize: 10, color: Colors.blueGrey)),
            Text(px.toStringAsFixed(dec), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5)),
            const SizedBox(width: 6),
            Text('${chg >= 0 ? '+' : ''}${chg.toStringAsFixed(2)}%', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: chg >= 0 ? Colors.green[800] : Colors.red[800])),
          ]));
        }),
      ])),
    );
  }

  Widget _chip(String txt) => Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3), decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(6)), child: Text(txt, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: Color(0xFF0F172A))));
}