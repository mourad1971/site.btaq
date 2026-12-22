import '../widgets/global_alert_hub.dart';
import '../data/exchange_order_protocols.dart';
import '../services/device_guard_service.dart';
import 'drawer_pager_screen.dart';
import 'exchange_vitrine_screen.dart';
import 'projection_ia_screen.dart';
import 'forum_guide_screen.dart';
import 'package:flutter/material.dart';
import '../services/api_client.dart';
import '../widgets/pro_widgets.dart';
import '../services/app_lock_service.dart';
import 'app_lock_screen.dart';
import 'global_vitrine_screen.dart';
import 'messaging_hub_screen.dart';
import 'quant_dictionary_screen.dart';
import 'cea_simulator_screen.dart';
import 'virtual_portfolio_screen.dart';
import 'account_screen.dart';
import 'login_screen.dart';
import 'orders_screen.dart';
import 'opcvm_terminal_screen.dart';
import 'positions_screen.dart';
import 'treasury_screen.dart';
import 'analytics_portfolio_screen.dart';

class MainShell extends StatefulWidget {
  static void Function(int)? onSwitchTab;
  static void Function(String code, String name)? onOpenExchange;
  static void Function()? onCloseExchange;
  static void switchTab(int i) => onSwitchTab?.call(i);
  const MainShell({super.key});
  @override State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _idx = 0, _selAcc = 0;
  List<Map<String, dynamic>> _comptes = [];
  String? _activeExCode;
  String? _activeExName;
  List<dynamic> _titres = [];
  final List<Widget> _pages = const [GlobalVitrineScreen(), QuantDictionaryScreen(), VirtualPortfolioScreen(), AccountScreen()];
  final List<String> _titles = const ['\u03b2TAQ.AI \u2022 Accueil', 'Dictionnaire Quant & IA', 'Compte Virtuel', 'Mon Compte & Abonnement'];

  @override void initState() {
    MainShell.onSwitchTab = (i) { if (mounted) _goTab(i); };
    MainShell.onOpenExchange = (c, n) { if (mounted) setState(() { _idx = 0; _activeExCode = c; _activeExName = n; }); };
    MainShell.onCloseExchange = () { if (mounted) setState(() { _activeExCode = null; _activeExName = null; ApiClient.selectedExchange = 'BVMT'; ExchangeOrderProtocols.activeExchange.value = 'BVMT'; }); }; super.initState(); _loadComptes(); }
  Future<void> _dialogNewAccount() async {
    final nameC = TextEditingController(text: 'Compte Principal');
    final cashC = TextEditingController(text: '25000');
    final brkC = TextEditingController(text: 'COURTIER TEST Btaq.AI');
    final mailC = TextEditingController(text: 'contact@btaq.tn');
    String env = 'CTO';
    final ok = await showDialog<bool>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, setS) => AlertDialog(
      title: const Text('Nouveau Compte Réel'),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: nameC, decoration: const InputDecoration(labelText: 'Nom du compte')),
        DropdownButtonFormField<String>(value: env, isExpanded: true, decoration: const InputDecoration(labelText: 'Enveloppe fiscale'), items: const [DropdownMenuItem(value: 'CTO', child: Text('CTO (Compte-Titres Ordinaire)')), DropdownMenuItem(value: 'CEA', child: Text('CEA (Compte Épargne en Actions)'))], onChanged: (v) => setS(() => env = v ?? 'CTO')),
        TextField(controller: cashC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Solde initial (DT)')),
        TextField(controller: brkC, decoration: const InputDecoration(labelText: 'Intermédiaire / Courtier')),
        TextField(controller: mailC, decoration: const InputDecoration(labelText: 'E-mail courtier')),
      ])),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')), ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Créer'))],
    )));
    if (ok == true) {
      final initCash = double.tryParse(cashC.text.replaceAll(' ', '').replaceAll(',', '.')) ?? 0;
      final res = await ApiClient.postAny('/real-portfolio/create-account', {'account_name': nameC.text, 'envelope': env, 'cash_dt': initCash, 'initial_cash': initCash, 'broker': brkC.text, 'broker_email': mailC.text});
      await _loadComptes();
      final newId = res['id'] ?? res['account_id'];
      if (mounted && _comptes.isNotEmpty) {
        final idx = newId != null ? _comptes.indexWhere((c) => '' == '') : (_comptes.length - 1);
        setState(() => _selAcc = idx >= 0 ? idx : (_comptes.length - 1));
      }
    }
  }
  Future<void> _dialogBroker() async {
    if (_comptes.isEmpty) { await _dialogNewAccount(); return; }
    final acc = _comptes[_selAcc];
    final brkC = TextEditingController(text: '${acc['broker'] ?? 'COURTIER TEST Btaq.AI'}');
    final mailC = TextEditingController(text: '${acc['broker_email'] ?? 'contact@btaq.tn'}');
    final refC = TextEditingController(text: '${acc['broker_client_ref'] ?? ''}');
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Configuration Courtier'),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: brkC, decoration: const InputDecoration(labelText: 'Intermédiaire en Bourse')),
        TextField(controller: mailC, decoration: const InputDecoration(labelText: 'E-mail de transmission')),
        TextField(controller: refC, decoration: const InputDecoration(labelText: 'Référence client')),
        TextButton.icon(onPressed: () { brkC.text = 'COURTIER TEST Btaq.AI'; mailC.text = 'contact@btaq.tn'; }, icon: const Icon(Icons.bolt, size: 16), label: const Text('Utiliser Courtier Test')),
      ])),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')), ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Enregistrer'))],
    ));
    if (ok == true) {
      await ApiClient.postAny('/real-portfolio/broker-config', {'account_id': acc['id'], 'broker': brkC.text, 'broker_email': mailC.text, 'broker_client_ref': refC.text});
      await _loadComptes();
    }
  }
  Future<void> _loadComptes() async {
    try {
      final p = await ApiClient.getPortefeuille();
      final raw = p['accounts'] ?? p['comptes'];
      final list = (raw is List) ? raw.map((e) => Map<String, dynamic>.from(e)).toList() : <Map<String, dynamic>>[];
      if (mounted) setState(() { _comptes = list; _titres = (p['titres'] is List) ? p['titres'] : []; if (_selAcc >= _comptes.length) _selAcc = 0; });
    } catch (_) {}
  }

  Future<void> _openPager(int idx, {bool needAcc = false}) async {
    if (needAcc) {
      await _openReal((a) => DrawerModulesPagerScreen(initialIndex: idx, acc: a, titres: _titres, onRefresh: _loadComptes));
      return;
    }
    Navigator.pop(context);
    final t = _titres.isNotEmpty ? _titres : await ApiClient.getTitres();
    if (!mounted) return;
    final a = _comptes.isNotEmpty ? _comptes[_selAcc] : <String, dynamic>{};
    await Navigator.push(context, MaterialPageRoute(builder: (_) => DrawerModulesPagerScreen(initialIndex: idx, acc: a, titres: t, onRefresh: _loadComptes)));
    DeviceGuardService.kickedReason.addListener(() {
      final msg = DeviceGuardService.kickedReason.value;
      if (msg != null && mounted) {
        DeviceGuardService.kickedReason.value = null;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.red, content: Text(msg)));
        Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
      }
    });
    _loadComptes();
  }

  Future<void> _openReal(Widget Function(Map<String, dynamic> acc) b) async {
    Navigator.pop(context);
    if (_comptes.isEmpty) await _loadComptes();
    if (!mounted) return;
    if (_comptes.isEmpty) { final tok = await ApiClient.getToken(); if (tok != null && tok.isNotEmpty) { await _loadComptes(); } if (!mounted) return; if (_comptes.isEmpty) { await Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen())); await _loadComptes(); if (!mounted || _comptes.isEmpty) return; } }




    await Navigator.push(context, MaterialPageRoute(builder: (_) => b(_comptes[_selAcc])));
    DeviceGuardService.kickedReason.addListener(() {
      final msg = DeviceGuardService.kickedReason.value;
      if (msg != null && mounted) {
        DeviceGuardService.kickedReason.value = null;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.red, content: Text(msg)));
        Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
      }
    });
    _loadComptes();
  }

  Widget _item(IconData ic, String label, Color col, VoidCallback onTap) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
    child: Material(color: Colors.white, borderRadius: BorderRadius.circular(12), child: ListTile(dense: true, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), leading: Icon(ic, color: col, size: 20), title: Text(label, style: TextStyle(color: col, fontWeight: FontWeight.bold, fontSize: 12.5)), onTap: onTap)),
  );

    Future<void> _goTab(int i) async {
    if (i == 3 && await AppLockService.isEnabled() && !AppLockService.isSessionUnlocked) {
      if (!mounted) return;
      final ok = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => const AppLockScreen()));
      if (ok != true || !mounted) return;
    }
    if (mounted) setState(() => _idx = i);
  }
  @override Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(backgroundColor: kNavy, foregroundColor: Colors.white, title: Text((_idx == 0 && _activeExName != null) ? '$_activeExName ($_activeExCode)' : _titles[_idx], style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)), actions: [const GlobalAlertBell(), if (_idx == 0 && _activeExCode != null) TextButton.icon(onPressed: () => setState(() { _activeExCode = null; _activeExName = null; ApiClient.selectedExchange = 'BVMT'; ExchangeOrderProtocols.activeExchange.value = 'BVMT'; }), icon: const Icon(Icons.public, color: kGold, size: 18), label: const Text('Bourses', style: TextStyle(color: kGold, fontWeight: FontWeight.bold, fontSize: 12)))]),
      onDrawerChanged: (o) { if (o) _loadComptes(); },
      drawer: Drawer(width: 255, backgroundColor: const Color(0xFFF1F5F9), child: SafeArea(child: ListView(padding: EdgeInsets.zero, children: [
        Container(padding: const EdgeInsets.all(14), decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF0A192F), Color(0xFF1E3A5F)])), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('PORTEFEUILLE R\u00c9EL', style: TextStyle(color: kGold, fontWeight: FontWeight.bold, fontSize: 12.5)),
          const SizedBox(height: 6),
          if (_comptes.isNotEmpty) DropdownButton<int>(dropdownColor: kNavy, value: _selAcc, isExpanded: true, underline: const SizedBox(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12.5), items: List.generate(_comptes.length, (i) => DropdownMenuItem(value: i, child: Text('${_comptes[i]['account_name'] ?? 'Compte'} (${_comptes[i]['envelope'] ?? 'CTO'})', overflow: TextOverflow.ellipsis))), onChanged: (v) => setState(() => _selAcc = v ?? 0))
          else const Text('Aucun compte configur\u00e9', style: TextStyle(color: Colors.white70, fontSize: 11.5)),
            const SizedBox(height: 8), Row(children: [Expanded(child: OutlinedButton.icon(style: OutlinedButton.styleFrom(foregroundColor: kGold, side: const BorderSide(color: kGold), padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4)), onPressed: _dialogNewAccount, icon: const Icon(Icons.add, size: 14), label: const Text('+ Compte', style: TextStyle(fontSize: 11)))), const SizedBox(width: 6), Expanded(child: OutlinedButton.icon(style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white54), padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4)), onPressed: _dialogBroker, icon: const Icon(Icons.settings, size: 14), label: const Text('Courtier', style: TextStyle(fontSize: 11))))]),
        ])),
        const SizedBox(height: 8),
            _item(Icons.swap_horiz, 'Spot', const Color(0xFF0A192F), () => _openPager(0, needAcc: true)),
            _item(Icons.candlestick_chart, "Carnet d'Ordres Temps R\u00e9el", const Color(0xFF0A192F), () => _openPager(1)),
        _item(Icons.flash_on, 'Carnet Lignes D\u00e9tenues', const Color(0xFF0A192F), () => _openPager(2, needAcc: true)),
        _item(Icons.account_balance_wallet, ApiClient.selectedExchange == 'BVMT' ? 'Tr\u00e9sorerie & Loi 96-112' : 'Tr\u00e9sorerie & Esp\u00e8ces', const Color(0xFF0A192F), () => _openPager(3, needAcc: true)),
        _item(Icons.ssid_chart, 'Analyse Technique & Alertes', const Color(0xFF0A192F), () => _openPager(4, needAcc: true)),
      const Padding(padding: EdgeInsets.fromLTRB(16, 12, 16, 4), child: Text('OUTILS IA & COMMUNAUT\u00c9', style: TextStyle(color: kNavy, fontWeight: FontWeight.bold, fontSize: 11))),
      _item(Icons.auto_graph, 'Projection IA & Golden Cross', kNavy, () => _openPager(5)),
      _item(Icons.forum, 'Forum Traders (Membres)', const Color(0xFF0A192F), () => _openPager(6)),
      _item(Icons.mark_chat_unread_outlined, 'Messagerie S\u00e9curis\u00e9e', const Color(0xFF0A192F), () => _openPager(7)),
              _item(Icons.auto_stories, 'Dictionnaire Bourse & Quant', const Color(0xFF0A192F), () => _openPager(8)),
              _item(Icons.menu_book, 'Manuel de l\u2019Application / Guide', const Color(0xFF0A192F), () => _openPager(9)),
      ]))),
      body: (_idx == 0 && _activeExCode != null) ? ExchangeVitrineBody(exchangeCode: _activeExCode!, exchangeName: _activeExName ?? _activeExCode!) : _pages[_idx],
      bottomNavigationBar: SafeArea(top: false, child: Column(mainAxisSize: MainAxisSize.min, children: [const BottomForumRequestBar(), BottomNavigationBar(currentIndex: _idx, type: BottomNavigationBarType.fixed, selectedItemColor: const Color(0xFFD4AF37), unselectedItemColor: Colors.blueGrey, onTap: _goTab, items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Accueil'),
        BottomNavigationBarItem(icon: Icon(Icons.calculate_outlined), activeIcon: Icon(Icons.calculate), label: 'Quant & IA'),
        BottomNavigationBarItem(icon: Icon(Icons.candlestick_chart_outlined), activeIcon: Icon(Icons.candlestick_chart), label: 'Compte Virtuel'),
        BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Mon Compte'),
      ]),])),
    );
  }
}

