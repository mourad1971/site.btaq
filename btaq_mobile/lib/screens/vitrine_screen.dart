import 'package:flutter/material.dart';
import '../services/api_client.dart';
import '../widgets/pro_widgets.dart';
import 'login_screen.dart';

class VitrineScreen extends StatefulWidget {
  const VitrineScreen({super.key});
  @override State<VitrineScreen> createState() => _VitrineScreenState();
}

class _VitrineScreenState extends State<VitrineScreen> {
  Map<String, dynamic> _idx = {}, _fg = {};
  List<dynamic> _macros = [], _opcvm = [], _gainers = [], _losers = [];
  int _totalOpcvm = 0;
  bool _loading = true;
  @override void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    final res = await Future.wait([
      ApiClient.getAny('/market/vitrine-summary').timeout(const Duration(seconds: 5)).catchError((_) => <String, dynamic>{}),
      ApiClient.getAny('/market/fear-greed').timeout(const Duration(seconds: 5)).catchError((_) => <String, dynamic>{}),
      ApiClient.getAny('/market/movers-signals').timeout(const Duration(seconds: 5)).catchError((_) => <String, dynamic>{}),
      ApiClient.getAny('/market/instruments').timeout(const Duration(seconds: 5)).catchError((_) => <String, dynamic>{}),
    ]);
    final v = res[0]; final fg = res[1]; final mv = res[2]; final inst = res[3];
    if (!mounted) return;
    final opList = inst['opcvm'] is List ? inst['opcvm'] as List : [];
    setState(() {
      _idx = v['indices'] is Map ? Map<String, dynamic>.from(v['indices']) : {};
      _macros = v['macros'] is List ? v['macros'] : [];
      _opcvm = v['opcvm_stats'] is List ? v['opcvm_stats'] : [];
      _totalOpcvm = (v['total_opcvm'] is num && (v['total_opcvm'] as num) > 0) ? (v['total_opcvm'] as num).toInt() : opList.length;
      _fg = fg is Map ? Map<String, dynamic>.from(fg) : {};
      _gainers = mv['gainers'] is List ? mv['gainers'] : [];
      _losers = mv['losers'] is List ? mv['losers'] : [];
      _loading = false;
    });
  }
  Widget _tblCard(List<String> hdrs, List<List<String>> rows) => proCard(Table(
    columnWidths: const {0: FlexColumnWidth(2.4), 1: FlexColumnWidth(1.5), 2: FlexColumnWidth(1.3)},
    border: TableBorder(horizontalInside: BorderSide(color: Colors.grey.shade200, width: 0.7)),
    children: [
      TableRow(decoration: const BoxDecoration(color: Color(0xFFF1F5F9)), children: hdrs.map((h) => Padding(padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6), child: Text(h, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: kNavy)))).toList()),
      ...rows.map((r) => TableRow(children: [
        Padding(padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6), child: Text(r[0], style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: kNavy))),
        Padding(padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6), child: Text(r[1], style: const TextStyle(fontSize: 10.5, color: Colors.black54))),
        Padding(padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6), child: Text(r[2], textAlign: TextAlign.right, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: signedColor(r[2], fallback: kNavy)))),
      ])),
    ],
  ));

  @override 
  static const Map<String, List<dynamic>> _fxMap = {
    'BVMT': ['DT', 1.0], 'TADAWUL': ['SAR', 3.75], 'JSE': ['ZAR', 18.2],
    'EGX': ['EGP', 49.5], 'KWX': ['KWD', 0.307], 'ADX': ['AED', 3.67],
    'CSE': ['MAD', 10.0], 'DFM': ['AED', 3.67], 'QSE': ['QAR', 3.64],
    'BRVM': ['FCFA', 605.0], 'ASE': ['JOD', 0.709],
  };
  String _fmtPlanPrice(double tnd, [String suffix = '']) {
    final ex = ApiClient.selectedExchange.toUpperCase();
    if (ex == 'BVMT' || tnd == 0) return '${tnd == 0 ? "0" : tnd.toStringAsFixed(tnd % 1 == 0 ? 0 : 1)} TND$suffix';
    final usd = (tnd / 3.09) * 1.30;
    final info = _fxMap[ex] ?? ['USD', 1.0];
    final loc = usd * (info[1] as double);
    final locStr = loc >= 100 ? loc.toStringAsFixed(0) : loc.toStringAsFixed(1);
    return '\$${usd.toStringAsFixed(1)} USD$suffix (? $locStr ${info[0]})';
  }

  @override
  Widget build(BuildContext context) {
    final open = DateTime.now().weekday <= 5 && DateTime.now().hour >= 9 && DateTime.now().hour < 15;
    final tv = '${_idx['tunindex_var'] ?? '0'}'.trim(), t20v = '${_idx['last_tunindex20_var'] ?? '0'}'.trim();
    final plans = [
      ['D?couverte', _fmtPlanPrice(0), 'Acc?s gratuit'], ['Pass Pro 48h/7j/30j', 'D?s ${_fmtPlanPrice(7.9)}', 'Court terme'],
      ['Pack ?tudiant', _fmtPlanPrice(24.5, '/an'), 'Tarif universitaire'], ['Pro Mensuel', _fmtPlanPrice(49, '/mois'), 'Temps r?el + IA'],
      ['Pro Annuel', _fmtPlanPrice(450, '/an'), '2 mois offerts'], ['Institutionnel', _fmtPlanPrice(149, '/mois'), 'Multi-mandats'],
    ];
    return RefreshIndicator(onRefresh: _load, child: ListView(padding: const EdgeInsets.fromLTRB(14, 14, 14, 86), children: [
      proBanner('\u03b2TAQ.AI \u2022 Intelligence Financi\u00e8re BVMT', open ? 'S\u00e9ance BVMT OUVERTE (09h00 \u2013 14h15)' : 'S\u00e9ance BVMT CL\u00d4TUR\u00c9E \u2022 Vol: ${_idx['session_vol_mdt'] ?? '-'}'),
      if (_loading) const Padding(padding: EdgeInsets.all(12), child: Center(child: CircularProgressIndicator())),
      proSectionHeader(Icons.show_chart, 'Indices BVMT & Sentiment', color: const Color(0xFF0A192F)),
      Row(children: [proKpiCard('TUNINDEX', '${_idx['tunindex_val'] ?? '-'}', '${tv.startsWith('-') ? '' : '+'}$tv %', badgeColor: const Color(0xFF0A192F)), const SizedBox(width: 8), proKpiCard('TUNINDEX20', '${_idx['last_tunindex20'] ?? '-'}', '${t20v.startsWith('-') ? '' : '+'}$t20v %', badgeColor: const Color(0xFF0A192F))]),
      const SizedBox(height: 8),
      Row(children: [proKpiCard('Fear & Greed BVMT', '${_fg['score'] ?? _fg['index'] ?? '-'} / 100', '${_fg['label'] ?? ''}', badgeColor: const Color(0xFFD4AF37)), const SizedBox(width: 8), proKpiCard('Univers OPCVM & FCP', '$_totalOpcvm fonds', 'Agr\u00e9\u00e9s CMF Tunisie', badgeColor: const Color(0xFF15803D))]),
      if (_macros.isNotEmpty) ...[proSectionHeader(Icons.account_balance, 'Indicateurs Macro BCT & INS', color: const Color(0xFF0A192F)), _tblCard(['Indicateur', 'R\u00e9f\u00e9rence', 'Valeur'], _macros.map((m) => ['${m['label'] ?? ''}'.replaceAll(RegExp(r'[^a-zA-Z0-9\s/%-]'), '').trim(), '${m['note'] ?? ''}', '${m['valeur'] ?? ''}']).toList())],
      if (_opcvm.isNotEmpty) ...[proSectionHeader(Icons.pie_chart, 'Barom\u00e8tre OPCVM & FCP (Perf. 1 An)', color: const Color(0xFF15803D)), _tblCard(['Cat\u00e9gorie CMF', 'Fonds / CEA', 'Perf. 1A'], _opcvm.map((o) { final avg = (o['avg_1y'] is num) ? o['avg_1y'] as num : 0.0; return ['${o['cmf_category'] ?? 'OPCVM'}', '${o['cnt'] ?? 0} (${o['cea_cnt'] ?? 0} CEA)', '${avg >= 0 ? '+' : ''}${avg.toStringAsFixed(2)}%']; }).toList())],
      proSectionHeader(Icons.handshake, 'Espace Partenaires Institutionnels', color: const Color(0xFFD4AF37)),
      Row(children: List.generate(2, (i) => Expanded(child: Container(margin: EdgeInsets.only(right: i == 0 ? 6 : 0, left: i == 1 ? 6 : 0), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: const Color(0xFF0A192F), borderRadius: BorderRadius.circular(12), border: Border.all(color: kGold, width: 1.2)), child: Column(children: [const Icon(Icons.apartment, color: kGold, size: 22), const SizedBox(height: 4), Text('EMPLACEMENT 0${i + 1}', style: const TextStyle(color: kGold, fontSize: 10, fontWeight: FontWeight.bold)), Text(i == 0 ? 'Banque Partenaire' : 'Soci\u00e9t\u00e9 de Gestion', textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 11))]))))),
      proSectionHeader(Icons.workspace_premium, 'Formules d\u2019Acc\u00e8s (Inscription directe)', color: kNavy),
      GridView.count(crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), childAspectRatio: 1.75, mainAxisSpacing: 8, crossAxisSpacing: 8, children: plans.map((pl) => InkWell(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LoginScreen(initialRegister: true, selectedPlan: pl[0]))), child: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: kNavy.withValues(alpha: 0.2))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(pl[0], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5, color: kNavy)), Text(pl[1], style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Color(0xFF15803D))), Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(pl[2], style: const TextStyle(fontSize: 9.5, color: Colors.black54)), const Icon(Icons.arrow_forward, size: 13, color: kGold)])])))).toList()),
    ]));
  }
}