import '../data/exchange_order_protocols.dart';
import '../services/api_client.dart';
import 'main_shell.dart';
import 'forum_guide_screen.dart';
import 'package:flutter/material.dart';
import 'orders_screen.dart';
import 'positions_screen.dart';
import 'treasury_screen.dart';
import 'analytics_portfolio_screen.dart';
import 'projection_ia_screen.dart';
import 'messaging_hub_screen.dart';
import 'quant_dictionary_screen.dart';

class DrawerModulesPagerScreen extends StatefulWidget {
  final int initialIndex;
  final Map<String, dynamic> acc;
  final List<dynamic> titres;
  final Future<void> Function() onRefresh;
  const DrawerModulesPagerScreen({super.key, required this.initialIndex, required this.acc, required this.titres, required this.onRefresh});

  @override
  State<DrawerModulesPagerScreen> createState() => _DrawerModulesPagerScreenState();
}

class _DrawerModulesPagerScreenState extends State<DrawerModulesPagerScreen> {
  late final PageController _ctrl;
  late int _idx;
  List<String> get _labels => [
    'Spot ${ApiClient.selectedExchange}', 'Carnet Temps Réel', 'Lignes Détenues', ApiClient.selectedExchange == 'BVMT' ? 'Trésorerie & Loi 96-112' : 'Trésorerie',
    'Analyse Technique', 'Projection IA', 'Forum Traders', 'Messagerie', 'Dictionnaire', 'Guide App'
  ];

  @override
  void _onEx() { if (mounted) setState(() {}); }
  @override
  void initState() {
    super.initState();
    ExchangeOrderProtocols.activeExchange.addListener(_onEx);
    _idx = widget.initialIndex.clamp(0, _labels.length - 1);
    _ctrl = PageController(initialPage: _idx);
  }

  @override
  void dispose() { ExchangeOrderProtocols.activeExchange.removeListener(_onEx); _ctrl.dispose(); super.dispose(); }

  void _jump(int target) {
    if (target < 0 || target >= _labels.length) return;
    setState(() => _idx = target);
    if (_ctrl.hasClients) _ctrl.animateToPage(target, duration: const Duration(milliseconds: 220), curve: Curves.easeOut);
  }

  final Map<int, Widget> _cache = {};

  @override
  Widget build(BuildContext context) {
    Widget buildPage(int i) {
      final exAcc = ApiClient.selectedExchange.toUpperCase() == 'BVMT' ? widget.acc : const <String, dynamic>{};
      switch (i) {
        case 0: return OrdersScreen(acc: exAcc, titres: widget.titres, onRefresh: widget.onRefresh);
        case 1: return const LiveOrderbookScreen();
        case 2: return PositionsScreen(acc: exAcc, onRefresh: widget.onRefresh);
        case 3: return TreasuryScreen(acc: exAcc, onRefresh: widget.onRefresh);
        case 4: return AnalyticsPortfolioScreen(acc: exAcc);
        case 5: return ProjectionIaScreen(titres: widget.titres);
        case 6: return const ForumTradersScreen();
        case 7: return const MessagingHubScreen();
        case 8: return const QuantDictionaryScreen();
        default: return const AppGuideScreen();
      }
    }
    _cache[_idx] ??= buildPage(_idx);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          Container(
            height: 34, color: const Color(0xFF1B2E4B), padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(children: [
              InkWell(onTap: _idx > 0 ? () => _jump(_idx - 1) : null, child: Icon(Icons.chevron_left, color: _idx > 0 ? const Color(0xFFD4AF37) : Colors.white24, size: 22)),
              Expanded(child: Center(child: Text('◀  ${_idx + 1}/${_labels.length} • ${_labels[_idx]}  ▶', style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 11.5, fontWeight: FontWeight.bold)))),
              InkWell(onTap: _idx < _labels.length - 1 ? () => _jump(_idx + 1) : null, child: Icon(Icons.chevron_right, color: _idx < _labels.length - 1 ? const Color(0xFFD4AF37) : Colors.white24, size: 22)),
            ]),
          ),
          Expanded(
            child: PageView.builder(
              controller: _ctrl,
              itemCount: _labels.length,
              onPageChanged: (i) => setState(() => _idx = i),
              itemBuilder: (_, i) => _cache[i] ??= buildPage(i),
            ),
          ),
        ]),
      ),
    
      bottomNavigationBar: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const BottomForumRequestBar(),
            BottomNavigationBar(
              currentIndex: 0,
              type: BottomNavigationBarType.fixed,
              selectedItemColor: Colors.blueGrey,
              unselectedItemColor: Colors.blueGrey,
              onTap: (i) { Navigator.of(context).pop(); MainShell.onSwitchTab?.call(i); },
              items: const [
                BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Accueil'),
                BottomNavigationBarItem(icon: Icon(Icons.calculate_outlined), label: 'Quant & IA'),
                BottomNavigationBarItem(icon: Icon(Icons.candlestick_chart_outlined), label: 'Compte Virtuel'),
                BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Mon Compte'),
              ],
            ),
          ],
        ),
      ),);
  }
}
