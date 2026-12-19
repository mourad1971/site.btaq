import 'package:flutter/material.dart';
import '../services/api_client.dart';
import '../widgets/pro_widgets.dart';
import 'orders_screen.dart';
import 'positions_screen.dart';
import 'treasury_screen.dart';
import 'analytics_portfolio_screen.dart';

class VirtualPortfolioScreen extends StatefulWidget {
  const VirtualPortfolioScreen({super.key});
  @override
  State<VirtualPortfolioScreen> createState() => _VirtualPortfolioScreenState();
}

class _VirtualPortfolioScreenState extends State<VirtualPortfolioScreen> {
  List<Map<String, dynamic>> _accs = [];
  List<dynamic> _titres = [];
  int _selIdx = 0;
  bool _loading = true;
  String? _err;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() { _loading = true; _err = null; });
    try {
      final d = await ApiClient.getAny('/virtual-portfolio/accounts');
      final t = await ApiClient.getTitres().catchError((_) => <dynamic>[]);
      final raw = List<dynamic>.from(d['accounts'] ?? []);
      if (mounted) setState(() { _accs = raw.map((e) => Map<String, dynamic>.from(e)).toList(); _titres = t; if (_selIdx >= _accs.length) _selIdx = 0; });
    } catch (e) { if (mounted) setState(() => _err = '$e'); }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _resetSim() async {
    await ApiClient.postAny('/virtual-portfolio/reset', {});
    await _load();
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Simulateur virtuel reinitialise (CTO 50 000 DT + CEA 20 000 DT)')));
  }

  void _openModule(Widget page) => Navigator.push(context, MaterialPageRoute(builder: (_) => page)).then((_) => _load());

  @override
  Widget build(BuildContext context) {
    final acc = _accs.isNotEmpty ? _accs[_selIdx] : <String, dynamic>{};
    final cash = numD(acc['cash_dt']), titres = numD(acc['titres_dt']), tot = numD(acc['total_dt']), pnl = numD(acc['pnl_dt']);
    return RefreshIndicator(onRefresh: _load, child: ListView(padding: const EdgeInsets.all(14), children: [
      proBanner('Simulateur Portefeuille Reel (Free)', 'Paper Trading BVMT identique au reel - Sans transmission courtier'),
      if (_accs.isNotEmpty) Row(children: [
        Expanded(child: DropdownButtonFormField<int>(isExpanded: true, value: _selIdx, decoration: const InputDecoration(labelText: 'Compte Simulateur (CTO / CEA)'), items: List.generate(_accs.length, (i) => DropdownMenuItem(value: i, child: Text('${_accs[i]['account_name']} (${_accs[i]['envelope']})', overflow: TextOverflow.ellipsis))), onChanged: (v) => setState(() => _selIdx = v ?? 0))),
        const SizedBox(width: 8),
        IconButton(tooltip: 'Reinitialiser le simulateur', onPressed: _loading ? null : _resetSim, icon: const Icon(Icons.restart_alt, color: kNavy)),
      ]),
      const SizedBox(height: 8),
      Row(children: [proKpiCard('Patrimoine Simule', '${fmtDt(tot)} DT', '${acc['envelope'] ?? 'CTO'}', badgeColor: kNavy), const SizedBox(width: 8), proKpiCard('Especes Dispo', '${fmtDt(cash)} DT', 'Liquidites', badgeColor: Colors.teal)]),
      const SizedBox(height: 6),
      Row(children: [proKpiCard('Titres Detenus', '${fmtDt(titres)} DT', '${(acc['positions'] as List? ?? []).length} lignes', badgeColor: const Color(0xFF1E3A5F)), const SizedBox(width: 8), proKpiCard('P&L Latent', '${pnl >= 0 ? '+' : ''}${fmtDt(pnl)} DT', pnl >= 0 ? 'Gain latent' : 'Moins-value', badgeColor: pnl >= 0 ? Colors.green : Colors.red)]),
      if (_err != null) Container(margin: const EdgeInsets.only(top: 8), padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(10)), child: Text('Info API : $_err', style: const TextStyle(color: Colors.red, fontSize: 12))),
      if (_loading) const Center(child: Padding(padding: EdgeInsets.all(14), child: CircularProgressIndicator())),
      if (_accs.isNotEmpty) ...[
        const SizedBox(height: 10),
        proSectionHeader(Icons.dashboard_customize, 'Cockpit Simulateur (Identique au Reel)'),
        _tile(Icons.swap_horiz, 'Spot BVMT (Passage d\'ordres simule)', 'Execution instantanee sans envoi courtier', const Color(0xFF15803D), () => _openModule(OrdersScreen(acc: acc, titres: _titres, onRefresh: _load, isVirtual: true))),
        _tile(Icons.flash_on, 'Carnet Lignes Detenues & AI Agent', 'Audit IA temps reel + Simulateur 3 Propositions', const Color(0xFFD4AF37), () => _openModule(PositionsScreen(acc: acc, onRefresh: _load, isVirtual: true))),
        _tile(Icons.account_balance_wallet, 'Tresorerie & Loi 96-112 (CEA / CTO)', 'Mouvements de caisse et ratio >= 80% CEA', const Color(0xFF0A192F), () => _openModule(TreasuryScreen(acc: acc, onRefresh: _load, isVirtual: true))),
        _tile(Icons.ssid_chart, 'Analyse Technique & Alertes', 'Suivi quantitatif du portefeuille virtuel', const Color(0xFF1E3A5F), () => _openModule(AnalyticsPortfolioScreen(acc: acc))),
      ],
    ]));
  }

  Widget _tile(IconData ic, String title, String sub, Color col, VoidCallback onTap) => Card(margin: const EdgeInsets.only(bottom: 8), child: ListTile(leading: CircleAvatar(backgroundColor: col.withValues(alpha: 0.14), child: Icon(ic, color: col)), title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)), subtitle: Text(sub, style: const TextStyle(fontSize: 11.5)), trailing: const Icon(Icons.chevron_right), onTap: onTap));
}
