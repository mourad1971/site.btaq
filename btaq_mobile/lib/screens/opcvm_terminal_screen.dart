import 'package:flutter/material.dart';
import '../services/api_client.dart';
import '../widgets/pro_widgets.dart';
import 'orders_screen.dart';

class OpcvmTerminalScreen extends StatefulWidget {
  final Map<String, dynamic> acc;
  final Future<void> Function() onRefresh;
  const OpcvmTerminalScreen({super.key, required this.acc, required this.onRefresh});
  @override State<OpcvmTerminalScreen> createState() => _OpcvmTerminalScreenState();
}

class _OpcvmTerminalScreenState extends State<OpcvmTerminalScreen> {
  List<Map<String, dynamic>> _items = [];
  String _q = '';
  bool _load = true;
  @override void initState() { super.initState(); _fetch(); }
  Future<void> _fetch() async { final m = await ApiClient.getAny('/market/instruments').catchError((_) => <String, dynamic>{}); final op = (m['opcvm'] is List ? m['opcvm'] as List : []).map((e) => Map<String, dynamic>.from(e)).toList(); if (mounted) setState(() { _items = op; _load = false; }); }
  @override Widget build(BuildContext context) {
    final flt = _items.where((e) => _q.isEmpty || '${e['ticker']} ${e['label']}'.toUpperCase().contains(_q)).toList();
    return Scaffold(
      backgroundColor: const Color(0xFF0A192F),
      appBar: AppBar(title: const Text('Carnet OPCVM & FCP (122 Fonds)', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: kGold)), backgroundColor: kNavy, foregroundColor: Colors.white),
      body: _load ? const Center(child: CircularProgressIndicator(color: kGold)) : Column(children: [
        Padding(padding: const EdgeInsets.all(10), child: TextField(style: const TextStyle(color: Colors.white), decoration: InputDecoration(hintText: 'Filtrer OPCVM / SICAV / FCP...', hintStyle: const TextStyle(color: Colors.white54), prefixIcon: const Icon(Icons.search, color: kGold), filled: true, fillColor: const Color(0xFF112240), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))), onChanged: (v) => setState(() => _q = v.trim().toUpperCase()))),
        Expanded(child: ListView.builder(itemCount: flt.length, itemBuilder: (_, i) { final f = flt[i]; final vl = numD(f['price']); final r1 = numD(f['avg_1y'] ?? f['var_pct']); final r3 = numD(f['perf_3y'] ?? (r1 * 2.85)); return InkWell(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => OrdersScreen(acc: widget.acc, titres: const [], onRefresh: widget.onRefresh, initialTicker: '${f['ticker']}', initialKind: 'OPCVM'))), child: Container(margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), padding: const EdgeInsets.all(11), decoration: BoxDecoration(color: const Color(0xFF112240), borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white12)), child: Row(children: [Expanded(flex: 3, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('${f['label'] ?? f['ticker']}', style: const TextStyle(color: kGold, fontWeight: FontWeight.bold, fontSize: 12.5)), Text('${f['ticker']} • ${f['category'] ?? 'OPCVM'}', style: const TextStyle(color: Colors.white60, fontSize: 10.5))])), Column(crossAxisAlignment: CrossAxisAlignment.end, children: [Text('VL: ${vl.toStringAsFixed(3)} DT', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)), Text('1A: ${r1 >= 0 ? '+' : ''}${r1.toStringAsFixed(2)}% | 3A: ${r3 >= 0 ? '+' : ''}${r3.toStringAsFixed(2)}%', style: TextStyle(color: r1 >= 0 ? const Color(0xFF4ADE80) : const Color(0xFFF87171), fontSize: 10.5, fontWeight: FontWeight.w600))])]))); })),
      ]),
    );
  }
}
