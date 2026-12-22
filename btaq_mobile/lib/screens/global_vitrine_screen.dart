import 'package:flutter/material.dart';
import '../services/api_client.dart';
import '../services/live_market_feed_service.dart';
import '../widgets/country_flag_bg.dart';
import '../widgets/institutional_footer.dart';
import 'exchange_vitrine_screen.dart';
import 'main_shell.dart';

class GlobalVitrineScreen extends StatefulWidget {
  const GlobalVitrineScreen({super.key});
  @override
  State<GlobalVitrineScreen> createState() => _GlobalVitrineScreenState();
}

class _GlobalVitrineScreenState extends State<GlobalVitrineScreen> {
  Map<String, dynamic> _hub = {};
  Map<String, double> _toUsd = Map<String, double>.from(LiveMarketFeedService.defaultFx);
  String _dispCurr = 'TND', _defaultEx = 'BVMT';
  bool _loading = true;
  static const _mena = ['BVMT', 'CSE', 'EGX', 'ASE', 'TADAWUL', 'ADX', 'DFM', 'QSE', 'KWX'];
  static const _afrique = ['JSE', 'BRVM'];
  static const _meta = <String, List<String>>{
    'BVMT': ['BVMT • Tunisie', 'TUNINDEX', 'TND', '19373.720', '1', '3', 'Lun–Ven', '-0.28', '26.4'],
    'CSE': ['Bourse de Casablanca • Maroc', 'MASI', 'MAD', '16153.36', '1', '2', 'Lun–Ven', '-0.08', '942.6'],
    'EGX': ['Egyptian Exchange • Égypte', 'EGX 30', 'EGP', '50029.36', '0', '2', 'Dim–Jeu', '2.09', '2250.0'],
    'ASE': ['Amman Stock Exchange • Jordanie', 'ASEGI', 'JOD', '4101.840', '0', '3', 'Dim–Jeu', '-0.25', '18.1'],
    'TADAWUL': ['Tadawul • Arabie Saoudite', 'TASI', 'SAR', '9750.13', '0', '2', 'Dim–Jeu', '-1.58', '9125.0'],
    'ADX': ['Abu Dhabi (ADX) • EAU', 'FADGI', 'AED', '10160.01', '1', '2', 'Lun–Ven', '-0.68', '2659.0'],
    'DFM': ['Dubai Financial Market • EAU', 'DFMGI', 'AED', '6863.30', '1', '2', 'Lun–Ven', '-0.01', '905.0'],
    'QSE': ['Qatar Stock Exchange • Qatar', 'QE Index', 'QAR', '10436.54', '0', '2', 'Dim–Jeu', '-0.42', '637.7'],
    'KWX': ['Boursa Kuwait • Koweït', 'Premier', 'KWD', '9106.400', '0', '3', 'Dim–Jeu', '-0.45', '44.2'],
    'JSE': ['Johannesburg (JSE) • Afrique Sud', 'JSE Top 40', 'ZAR', '100047.81', '1', '2', 'Lun–Ven', '0.80', '26500.0'],
    'BRVM': ['BRVM • UEMOA (8 Pays)', 'BRVM Comp.', 'XOF', '476.88', '1', '2', 'Lun–Ven', '0.25', '18701.0'],
  };
  @override
  void initState() { super.initState(); _load(); }
  void _apply(Map<String, dynamic> st) {
    if (st['markets'] is Map) _hub = Map<String, dynamic>.from(st['markets']);
    if (st['fx_rates'] is Map) (st['fx_rates'] as Map).forEach((k, v) { if (v is num && v > 0) _toUsd[k.toString()] = v.toDouble(); });
  }
  Future<void> _load() async {
    setState(() => _loading = true);
    _apply(await LiveMarketFeedService.loadCached());
    if (mounted) setState(() {});
    _apply(await LiveMarketFeedService.refreshAll());
    if (mounted) setState(() => _loading = false);
  }
  double _conv(double v, String from, String to) => v * (_toUsd[from] ?? 1.0) / (_toUsd[to] ?? 1.0);
  int _dec(String c) => (c == 'TND' || c == 'JOD' || c == 'KWD') ? 3 : 2;
  bool _isOpen(String mf) { final w = DateTime.now().toUtc().weekday; return mf == '1' ? (w >= 1 && w <= 5) : (w == 7 || (w >= 1 && w <= 4)); }

  Widget _adBanner(String tag, String title, String sub, IconData ic) => Container(
    margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF0A192F), Color(0xFF1B365D)]), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFD4AF37))),
    child: Row(children: [CircleAvatar(backgroundColor: const Color(0x26D4AF37), child: Icon(ic, color: const Color(0xFFD4AF37), size: 20)), const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: const Color(0xFFD4AF37), borderRadius: BorderRadius.circular(4)), child: Text(tag, style: const TextStyle(color: Color(0xFF0A192F), fontSize: 9.5, fontWeight: FontWeight.bold))), const SizedBox(height: 4), Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12.5)), Text(sub, style: const TextStyle(color: Colors.white70, fontSize: 11))]))]),
  );

  Widget _tile(String code, bool isEn) {
    final m = _meta[code]!; final raw = _hub[code] is Map ? _hub[code] as Map : {};
    final apiLast = (raw['last'] as num?)?.toDouble() ?? 0.0;
    final last = apiLast > 0 ? apiLast : double.parse(m[3]);
    final chg = apiLast > 0 ? ((raw['change_pct'] as num?)?.toDouble() ?? double.parse(m[7])) : double.parse(m[7]);
    final capBn = double.parse(m[8]); final open = _isOpen(m[4]); final dNative = int.parse(m[5]);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0x330A192F))),
      child: Stack(children: [
        Positioned.fill(child: CountryFlagBg(code: code, opacity: 0.52)),
        Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(stops: const [0.0, 0.55, 1.0], colors: [Colors.white.withValues(alpha: 0.86), Colors.white.withValues(alpha: 0.62), Colors.white.withValues(alpha: 0.14)])))),
        ListTile(
          onTap: () async { await ApiClient.setExchange(code); if (!mounted) return; if (MainShell.onOpenExchange != null) { MainShell.onOpenExchange!(code, m[0]); } else { Navigator.push(context, MaterialPageRoute(builder: (_) => ExchangeVitrineScreen(exchangeCode: code, exchangeName: m[0]))); } },
          title: Text('${m[0]} ($code)', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0A192F))),
          subtitle: Text('${m[1]} : ${last.toStringAsFixed(dNative)} pts (${chg >= 0 ? '+' : ''}${chg.toStringAsFixed(2)}%)\nCap. : ${capBn.toStringAsFixed(1)} Md ${m[2]} (≈ ${_conv(capBn, m[2], _dispCurr).toStringAsFixed(1)} Md $_dispCurr) • ${m[6]} • ${open ? (isEn ? 'OPEN' : 'OUVERT') : (isEn ? 'CLOSED' : 'FERMÉ')}', style: const TextStyle(fontSize: 11.2, color: Color(0xFF0F172A), fontWeight: FontWeight.w600)),
          trailing: IconButton(icon: Icon(_defaultEx == code ? Icons.star : Icons.star_border, color: _defaultEx == code ? const Color(0xFFD4AF37) : const Color(0xFF334155)), onPressed: () async { setState(() => _defaultEx = code); await ApiClient.setExchange(code); }),
        ),
      ]),
    );
  }

  Widget _drawerCard(String title, String sub, IconData ic, List<String> codes, bool isEn) => Card(
    margin: const EdgeInsets.only(bottom: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: const BorderSide(color: Color(0x66D4AF37))),
    child: ExpansionTile(initiallyExpanded: true, collapsedBackgroundColor: const Color(0xFF0A192F), backgroundColor: Colors.white, iconColor: const Color(0xFFD4AF37), collapsedIconColor: const Color(0xFFD4AF37), leading: Icon(ic, color: const Color(0xFFD4AF37)), title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFFD4AF37))), subtitle: Text(sub, style: const TextStyle(fontSize: 11, color: Colors.grey)), children: codes.map((c) => _tile(c, isEn)).toList()),
  );

  @override
  Widget build(BuildContext context) {
    final isEn = ApiClient.selectedLang == 'en';
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      body: RefreshIndicator(onRefresh: _load, child: ListView(padding: const EdgeInsets.all(14), children: [
        Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF0A192F), Color(0xFF162B4D)]), borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0x66D4AF37))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(isEn ? 'βTAQ.AI GLOBAL MARKETS HUB (11)' : 'VITRINE GLOBALE MULTI-MARCHÉS (11)', style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold, fontSize: 13.5)),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: Container(height: 38, padding: const EdgeInsets.symmetric(horizontal: 10), decoration: BoxDecoration(color: const Color(0xFF0A192F), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFD4AF37))), child: DropdownButtonHideUnderline(child: DropdownButton<String>(value: _dispCurr, isExpanded: true, dropdownColor: const Color(0xFF0A192F), iconEnabledColor: const Color(0xFFD4AF37), style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600), items: const [DropdownMenuItem(value: 'TND', child: Text('TND • Dinar Tunisien (3 déc.)')), DropdownMenuItem(value: 'USD', child: Text('USD • Dollar US (2 déc.)')), DropdownMenuItem(value: 'MAD', child: Text('MAD • Dirham Marocain (2 déc.)')), DropdownMenuItem(value: 'EGP', child: Text('EGP • Livre Égyptienne (2 déc.)')), DropdownMenuItem(value: 'JOD', child: Text('JOD • Dinar Jordanien (3 déc.)')), DropdownMenuItem(value: 'SAR', child: Text('SAR • Riyal Saoudien (2 déc.)')), DropdownMenuItem(value: 'AED', child: Text('AED • Dirham EAU (2 déc.)')), DropdownMenuItem(value: 'QAR', child: Text('QAR • Riyal Qatari (2 déc.)')), DropdownMenuItem(value: 'KWD', child: Text('KWD • Dinar Koweïtien (3 déc.)')), DropdownMenuItem(value: 'ZAR', child: Text('ZAR • Rand Sud-Africain (2 déc.)')), DropdownMenuItem(value: 'XOF', child: Text('XOF • Franc CFA UEMOA (2 déc.)'))], onChanged: (v) { if (v != null) setState(() => _dispCurr = v); })))),
            const SizedBox(width: 8),
            InkWell(onTap: () async { await ApiClient.setLang(isEn ? 'fr' : 'en'); setState(() {}); }, child: Container(height: 38, padding: const EdgeInsets.symmetric(horizontal: 12), alignment: Alignment.center, decoration: BoxDecoration(color: const Color(0xFFD4AF37), borderRadius: BorderRadius.circular(8)), child: Text(isEn ? 'FR / EN' : 'EN / FR', style: const TextStyle(color: Color(0xFF0A192F), fontWeight: FontWeight.bold, fontSize: 11.5)))),
          ]),
        ])),
        const SizedBox(height: 12),
        if (_loading) const LinearProgressIndicator(color: Color(0xFFD4AF37)),
        _drawerCard(isEn ? '1. MENA EXCHANGES (9)' : '1. BOURSES MENA (9)', isEn ? 'Maghreb, Levant & GCC • Foreign Access Open' : 'Maghreb, Levant & Golfe • Investissement étranger ouvert', Icons.account_balance, _mena, isEn),
        _drawerCard(isEn ? '2. AFRICAN EXCHANGES (2)' : '2. BOURSES AFRICAINES (2)', isEn ? 'JSE South Africa & BRVM UEMOA • Direct Access' : 'JSE Afrique du Sud & BRVM UEMOA • Accès direct', Icons.public, _afrique, isEn),
        _adBanner(isEn ? 'SPONSORED • INTERNATIONAL ACCESS' : 'PARTENAIRE • ACCÈS INTERNATIONAL', isEn ? 'Open a Foreign Custody Account (MENA & Africa)' : 'Ouvrez un compte titres étranger (MENA & Afrique)', isEn ? 'Multi-currency execution & capital repatriation compliant' : 'Exécution multi-devises et rapatriement garanti des capitaux', Icons.verified_user),
        _adBanner(isEn ? 'SPONSORED • INSTITUTIONAL DESK' : 'ESPACE PUB • DESK INSTITUTIONNEL', isEn ? 'βTAQ.AI Global API & Quant Signals for Funds' : 'API Globale βTAQ.AI & Signaux Quantitatifs pour Fonds', isEn ? 'Low-latency feeds across 11 MENA & African exchanges' : 'Flux haute disponibilité sur 11 places MENA & Afrique', Icons.campaign),
        const InstitutionalFooter(isGlobal: true),
      ])),
    );
  }
}