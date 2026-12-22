import '../data/exchange_order_protocols.dart';
import '../widgets/exchange_calibrated_board.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/exchange_profiles_data.dart';
import '../services/api_client.dart';
import '../services/live_market_feed_service.dart';
import '../widgets/country_flag_bg.dart';
import '../widgets/institutional_footer.dart';
import 'cea_simulator_screen.dart';
import 'main_shell.dart';

class ExchangeVitrineScreen extends StatelessWidget {
  final String exchangeCode, exchangeName;
  const ExchangeVitrineScreen({super.key, required this.exchangeCode, required this.exchangeName});
  @override
  Widget build(BuildContext context) {
    final isEn = ApiClient.selectedLang == 'en';
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(toolbarHeight: 46, backgroundColor: const Color(0xFF0A192F), foregroundColor: Colors.white, title: Text('$exchangeName ($exchangeCode)', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)), leading: IconButton(icon: const Icon(Icons.arrow_back, size: 20), onPressed: () => Navigator.pop(context))),
      body: ExchangeVitrineBody(exchangeCode: exchangeCode, exchangeName: exchangeName),
      bottomNavigationBar: BottomNavigationBar(currentIndex: 0, type: BottomNavigationBarType.fixed, selectedItemColor: const Color(0xFF0A192F), unselectedItemColor: Colors.blueGrey, onTap: (i) { Navigator.pop(context); MainShell.switchTab(i); }, items: [BottomNavigationBarItem(icon: const Icon(Icons.home_outlined), label: isEn ? 'Home' : 'Accueil'), BottomNavigationBarItem(icon: const Icon(Icons.calculate_outlined), label: 'Quant & IA'), BottomNavigationBarItem(icon: const Icon(Icons.candlestick_chart_outlined), label: isEn ? 'Virtual' : 'Compte Virtuel'), BottomNavigationBarItem(icon: const Icon(Icons.person_outline), label: isEn ? 'Account' : 'Mon Compte')]),
    );
  }
}

class ExchangeVitrineBody extends StatefulWidget {
  final String exchangeCode, exchangeName;
  const ExchangeVitrineBody({super.key, required this.exchangeCode, required this.exchangeName});
  @override
  State<ExchangeVitrineBody> createState() => _ExchangeVitrineBodyState();
}

class _ExchangeVitrineBodyState extends State<ExchangeVitrineBody> {
  void _syncEx() { final c = widget.exchangeCode.toUpperCase(); ExchangeOrderProtocols.activeExchange.value = c; ApiClient.selectedExchange = c; }
  late Map<String, dynamic> _data;
  Map<String, double> _fx = Map<String, double>.from(LiveMarketFeedService.defaultFx);
  String _dispCurr = 'USD', _syncLabel = 'Cache 0 ms';
  bool _syncing = true;

  @override
  void initState() { super.initState(); _syncEx(); _init(); }
  @override
  void didUpdateWidget(covariant ExchangeVitrineBody old) { super.didUpdateWidget(old); if (old.exchangeCode != widget.exchangeCode) _init(); }
  Future<void> _init() async {
    _data = Map<String, dynamic>.from(ExchangeProfilesData.forCode(widget.exchangeCode));
    _dispCurr = _data['currency'].toString();
    setState(() => _syncing = true);
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('btaq_v2_cache_${widget.exchangeCode}');
    if (saved != null) { try { final m = jsonDecode(saved); if (m is Map<String, dynamic>) _data = {..._data, ...m}; } catch (_) {} }
    final cachedHub = await LiveMarketFeedService.loadCached();
    _applyHub(cachedHub);
    if (mounted) setState(() {});
final exRes = await ApiClient.getAny('/market/exchange/${widget.exchangeCode}').catchError((_) => <String, dynamic>{});
    if (exRes is Map && exRes['equities'] is List && (exRes['equities'] as List).isNotEmpty && mounted) {
      final byT = {for (final e in (exRes['equities'] as List)) '${e['ticker']}'.toUpperCase(): e}; final base = (_data['stocks'] as List? ?? []); final list = base.map((s) { final t = '${s[0]}'.toUpperCase(); final m = byT[t]; return m != null ? [s[0], s[1], (m['last'] as num?)?.toDouble() ?? s[2], (m['change_pct'] as num?)?.toDouble() ?? s[3]] : s; }).toList();
      setState(() { _data['stocks'] = list; });
    }
    final fresh = await LiveMarketFeedService.refreshAll();
    _applyHub(fresh);
    await prefs.setString('btaq_v2_cache_${widget.exchangeCode}', jsonEncode({'idxVal': _data['idxVal'], 'idxChg': _data['idxChg']}));
    if (mounted) setState(() { _syncing = false; _syncLabel = 'Live Sync'; });
  }

  void _applyHub(Map<String, dynamic> hub) {
    if (hub['fx_rates'] is Map) (hub['fx_rates'] as Map).forEach((k, v) { if (v is num && v > 0) _fx[k.toString()] = v.toDouble(); });
    final mk = hub['markets'] is Map ? hub['markets'][widget.exchangeCode] : null;
    if (mk is Map && (mk['last'] as num? ?? 0) > 0) { _data['idxVal'] = (mk['last'] as num).toDouble(); if (mk['change_pct'] is num) _data['idxChg'] = (mk['change_pct'] as num).toDouble(); }
  }

  double _conv(double v, String from, String to) => v * (_fx[from] ?? 1.0) / (_fx[to] ?? 1.0);
  int _dec(String c) => (c == 'TND' || c == 'JOD' || c == 'KWD') ? 3 : 2;

  Widget _section(String title, String sub, IconData ic, List<Widget> children, {bool open = true}) => Card(
    margin: const EdgeInsets.only(bottom: 8), elevation: 0.5,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11), side: const BorderSide(color: Color(0x55D4AF37), width: 0.8)),
    child: ExpansionTile(initiallyExpanded: open, dense: true, tilePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0), collapsedBackgroundColor: const Color(0xFF0A192F), backgroundColor: Colors.white, iconColor: const Color(0xFFD4AF37), collapsedIconColor: const Color(0xFFD4AF37), leading: Icon(ic, color: const Color(0xFFD4AF37), size: 18), title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5, color: Color(0xFFD4AF37))), subtitle: Text(sub, style: const TextStyle(fontSize: 10.5, color: Colors.grey)), children: children),
  );

  @override
  Widget build(BuildContext context) {
    final dec = (_data['dec'] as int?) ?? 2; final curr = _data['currency'].toString();
    final idxVal = (_data['idxVal'] as num).toDouble(); final idxChg = (_data['idxChg'] as num).toDouble();
    final laws = (_data['laws'] as List).cast<String>(); final stocks = (_data['stocks'] as List);
    return RefreshIndicator(onRefresh: _init, child: ListView(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8), children: [
      Container(clipBehavior: Clip.antiAlias, decoration: BoxDecoration(color: const Color(0xFF0A192F), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFD4AF37), width: 0.9)), child: Stack(children: [
        Positioned.fill(child: CountryFlagBg(code: widget.exchangeCode, opacity: 0.26)),
        Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(stops: const [0.0, 0.65, 1.0], colors: [const Color(0xFF0A192F).withValues(alpha: 0.94), const Color(0xFF0A192F).withValues(alpha: 0.78), const Color(0xFF0A192F).withValues(alpha: 0.35)])))),
        Padding(padding: const EdgeInsets.all(11), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            if (MainShell.onOpenExchange != null) InkWell(onTap: () => MainShell.switchTab(0), child: const Padding(padding: EdgeInsets.only(right: 6), child: Icon(Icons.grid_view_rounded, color: Color(0xFFD4AF37), size: 17))),
            Expanded(child: Text('${_data['country']} • ${widget.exchangeCode}', style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold, fontSize: 12))),
            Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: const Color(0x26D4AF37), borderRadius: BorderRadius.circular(5)), child: Text(_syncing ? '⚡ Cache 0 ms' : '🟢 $_syncLabel', style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 9.5, fontWeight: FontWeight.bold))),
          ]),
          const SizedBox(height: 5),
          Row(children: [Expanded(child: Text('${_data['idxName']} : ${idxVal.toStringAsFixed(dec)} pts', style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold))), Text('${idxChg >= 0 ? '+' : ''}${idxChg.toStringAsFixed(2)}%', style: TextStyle(color: idxChg >= 0 ? Colors.greenAccent : Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 13))]),
          const SizedBox(height: 6),
          Row(children: [
            Expanded(child: Text('${_data['days']}', style: const TextStyle(color: Colors.white70, fontSize: 10.5))),
            Container(height: 28, padding: const EdgeInsets.symmetric(horizontal: 8), decoration: BoxDecoration(color: const Color(0xFF162B4D), borderRadius: BorderRadius.circular(6), border: Border.all(color: const Color(0xFFD4AF37), width: 0.8)), child: DropdownButtonHideUnderline(child: DropdownButton<String>(value: _dispCurr, dropdownColor: const Color(0xFF0A192F), iconEnabledColor: const Color(0xFFD4AF37), style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold), items: ['TND', 'USD', 'MAD', 'EGP', 'JOD', 'SAR', 'AED', 'QAR', 'KWD', 'ZAR', 'XOF'].map((c) => DropdownMenuItem(value: c, child: Text('Devise : $c'))).toList(), onChanged: (v) { if (v != null) setState(() => _dispCurr = v); }))),
          ]),
        ])),
      ])),
      const SizedBox(height: 8),
      if (_syncing) const LinearProgressIndicator(minHeight: 2, color: Color(0xFFD4AF37)),
      _section('1. VALEURS PHARES (${widget.exchangeCode})', '$_syncLabel ($curr) • Conversion $_dispCurr', Icons.candlestick_chart, stocks.map((s) { final p = (s[2] as num).toDouble(); final c = (s[3] as num).toDouble(); final conv = _conv(p, curr, _dispCurr); return ListTile(dense: true, visualDensity: VisualDensity.compact, title: Text('${s[1]} (${s[0]})', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF0A192F))), subtitle: Text('${p.toStringAsFixed(dec)} $curr • ≈ ${conv.toStringAsFixed(_dec(_dispCurr))} $_dispCurr', style: const TextStyle(fontSize: 11)), trailing: Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: c >= 0 ? Colors.green.withValues(alpha: 0.12) : Colors.red.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(5)), child: Text('${c >= 0 ? '+' : ''}${c.toStringAsFixed(2)}%', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: c >= 0 ? Colors.green[800] : Colors.red[800])))); }).toList()),
      ExchangeCalibratedBoard(exchangeCode: widget.exchangeCode, currency: _dispCurr),
        _section('2. CHIFFRE PHARE & MACRO PAYS', _data['statVal'].toString(), Icons.analytics, [ListTile(dense: true, title: Text(_data['statVal'].toString(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5, color: Color(0xFF0A192F))), subtitle: Text(_data['statSub'].toString(), style: const TextStyle(fontSize: 11)))]),
      _section('3. RÈGLEMENTS & LOIS EN VIGUEUR', 'Accès étranger, rapatriement & fiscalité (${_data['country']})', Icons.gavel, laws.map((l) => Padding(padding: const EdgeInsets.fromLTRB(12, 4, 12, 6), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('• ', style: TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold)), Expanded(child: Text(l, style: const TextStyle(fontSize: 11.2, color: Color(0xFF0F172A), height: 1.3)))]))).toList()),
      if (widget.exchangeCode == 'BVMT') Card(margin: const EdgeInsets.only(bottom: 8), color: const Color(0xFF0A192F), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: const BorderSide(color: Color(0xFFD4AF37), width: 0.8)), child: ListTile(dense: true, leading: const Icon(Icons.calculate, color: Color(0xFFD4AF37), size: 20), title: const Text('Simulateur Fiscal CEA (Loi n° 96-112)', style: TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold, fontSize: 12)), subtitle: const Text('Réservé au marché tunisien BVMT', style: TextStyle(color: Colors.white70, fontSize: 10.5)), trailing: const Icon(Icons.chevron_right, color: Color(0xFFD4AF37)), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CeaSimulatorScreen())))),
      Container(margin: const EdgeInsets.only(bottom: 6), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF0A192F), Color(0xFF1B365D)]), borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0x99D4AF37), width: 0.8)), child: Row(children: [const Icon(Icons.account_balance, color: Color(0xFFD4AF37), size: 17), const SizedBox(width: 8), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('PUB LOCALE • ${_data['country'].toString().toUpperCase()}', style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 9.5, fontWeight: FontWeight.bold)), Text('Courtier agréé ${widget.exchangeCode} • Ouverture compte & ordres en $curr', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600))]))])),
      Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF0A192F), Color(0xFF162B4D)]), borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0x99D4AF37), width: 0.8)), child: Row(children: [const Icon(Icons.campaign, color: Color(0xFFD4AF37), size: 17), const SizedBox(width: 8), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('PARTENAIRE LOCAL • ${widget.exchangeCode}', style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 9.5, fontWeight: FontWeight.bold)), Text('OPCVM & Gestion d’actifs ${_data['country']} • Rendement en $curr', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600))]))])),
      InstitutionalFooter(exchangeCode: widget.exchangeCode, isGlobal: false),
    ]));
  }
}