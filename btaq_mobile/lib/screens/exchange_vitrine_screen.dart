import 'package:flutter/material.dart';
import '../data/market_static_data.dart';
import '../services/api_client.dart';
import 'main_shell.dart';
import 'vitrine_screen.dart';

class ExchangeVitrineScreen extends StatelessWidget {
  final String exchangeCode, exchangeName;
  const ExchangeVitrineScreen({super.key, required this.exchangeCode, required this.exchangeName});

  @override
  Widget build(BuildContext context) {
    final isEn = ApiClient.selectedLang == 'en';
    final d = MarketStaticData.details[exchangeCode];
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A192F), foregroundColor: Colors.white,
        title: Text('$exchangeName ($exchangeCode)', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
      ),
      body: ExchangeVitrineBody(exchangeCode: exchangeCode, exchangeName: exchangeName),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0, type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF0A192F), unselectedItemColor: Colors.blueGrey,
        onTap: (i) { Navigator.pop(context); MainShell.switchTab(i); },
        items: [
          BottomNavigationBarItem(icon: const Icon(Icons.home_outlined), label: isEn ? 'Home' : 'Accueil'),
          BottomNavigationBarItem(icon: const Icon(Icons.calculate_outlined), label: isEn ? 'CEA Sim' : 'Simulateur CEA'),
          BottomNavigationBarItem(icon: const Icon(Icons.candlestick_chart_outlined), label: isEn ? 'Virtual' : 'Compte Virtuel'),
          BottomNavigationBarItem(icon: const Icon(Icons.person_outline), label: isEn ? 'Account' : 'Mon Compte'),
        ],
      ),
    );
  }

  Widget _kpi(String t, String v, String sub) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(t, style: const TextStyle(fontSize: 11, color: Colors.black54)),
        const SizedBox(height: 4),
        Text(v, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0A192F))),
        Text(sub, style: const TextStyle(fontSize: 11, color: Colors.teal)),
      ]),
    ),
  );
}


Widget _kpi(String t, String v, String sub) => Expanded(child: Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(t, style: const TextStyle(fontSize: 11, color: Colors.black54)), const SizedBox(height: 4), Text(v, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0A192F))), Text(sub, style: const TextStyle(fontSize: 11, color: Colors.teal))])));

class ExchangeVitrineBody extends StatelessWidget {
  final String exchangeCode, exchangeName;
  const ExchangeVitrineBody({super.key, required this.exchangeCode, required this.exchangeName});

  @override
  Widget build(BuildContext context) {
    final isEn = ApiClient.selectedLang == 'en';
    final d = MarketStaticData.details[exchangeCode];
    return d == null ? const VitrineScreen() : ListView(padding: const EdgeInsets.all(14), children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF0A192F), Color(0xFF1E3A5F)]), borderRadius: BorderRadius.circular(14)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('βTAQ.AI • ${isEn ? d['banner_en'] : d['banner_fr']}', style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 6),
            Text('${isEn ? d['hours_en'] : d['hours_fr']}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
          ]),
        ),
        const SizedBox(height: 12),
        Row(children: [
          _kpi(d['idx1'][0], d['idx1'][1], d['idx1'][2]),
          const SizedBox(width: 8),
          _kpi(d['idx2'][0], d['idx2'][1], d['idx2'][2]),
        ]),
        const SizedBox(height: 8),
        Row(children: [
          _kpi(d['kpi1'][0], d['kpi1'][1], exchangeCode),
          const SizedBox(width: 8),
          _kpi(d['kpi2'][0], d['kpi2'][1], isEn ? 'Official Rules' : 'Règles officielles'),
        ]),
        const SizedBox(height: 14),
        Text(isEn ? 'Macro & Central Bank' : 'Indicateurs Macro & Banque Centrale', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0A192F))),
        const SizedBox(height: 6),
        ...(d['macro'] as List).map((r) => Card(child: ListTile(dense: true, title: Text(r[0]), subtitle: Text(r[1]), trailing: Text(r[2], style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0A192F)))))),
        const SizedBox(height: 12),
        Text(isEn ? 'Leading Equities' : 'Valeurs Phares', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0A192F))),
        const SizedBox(height: 6),
        ...(d['stocks'] as List).map((s) => Card(child: ListTile(dense: true, title: Text('${s[1]} (${s[0]})', style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(s[2]), trailing: Text(s[3], style: TextStyle(fontWeight: FontWeight.bold, color: '${s[3]}'.startsWith('-') ? Colors.red : Colors.green))))),
      ]);
  }
}
