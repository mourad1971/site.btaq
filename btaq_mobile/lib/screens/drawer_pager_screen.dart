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
  static const _labels = [
    'Spot BVMT', 'Carnet Temps Réel', 'Lignes Détenues', 'Trésorerie',
    'Analyse Technique', 'Projection IA', 'Forum Traders', 'Messagerie', 'Dictionnaire', 'Guide App'
  ];

  @override
  void initState() {
    super.initState();
    _idx = widget.initialIndex.clamp(0, _labels.length - 1);
    _ctrl = PageController(initialPage: _idx);
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  void _jump(int target) {
    if (target < 0 || target >= _labels.length) return;
    _ctrl.animateToPage(target, duration: const Duration(milliseconds: 260), curve: Curves.easeOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      OrdersScreen(acc: widget.acc, titres: widget.titres, onRefresh: widget.onRefresh),
      const LiveOrderbookScreen(),
      PositionsScreen(acc: widget.acc, onRefresh: widget.onRefresh),
      TreasuryScreen(acc: widget.acc, onRefresh: widget.onRefresh),
      AnalyticsPortfolioScreen(acc: widget.acc),
      ProjectionIaScreen(titres: widget.titres),
      const ForumTradersScreen(),
      const MessagingHubScreen(),
      const QuantDictionaryScreen(),
      const AppGuideScreen(),
    ];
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
          Expanded(child: PageView(controller: _ctrl, onPageChanged: (i) => setState(() => _idx = i), children: pages)),
        ]),
      ),
    );
  }
}
