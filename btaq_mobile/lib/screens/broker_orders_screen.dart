import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/api_client.dart';
import 'messaging_hub_screen.dart';

class BrokerOrdersScreen extends StatefulWidget {
  const BrokerOrdersScreen({super.key});
  @override
  State<BrokerOrdersScreen> createState() => _BrokerOrdersScreenState();
}

class _BrokerOrdersScreenState extends State<BrokerOrdersScreen> {
  List _orders = [];
  bool _loading = true;
  String _filter = 'TOUS';

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    final raw = await ApiClient.getRaw('/messaging/overview?exchange=${ApiClient.selectedExchange}'); final res = raw.statusCode < 300 ? jsonDecode(raw.body) : {};
    if (mounted) {
      setState(() {
        _orders = (res is Map && res['broker_threads'] is List) ? res['broker_threads'] : [];
        _loading = false;
      });
    }
  }

  Future<void> _remind(String ref) async {
    final r = await ApiClient.postRaw('/messaging/broker/$ref/remind', {});
    if (mounted) {
      final d = r.statusCode < 300 ? jsonDecode(r.body) : {};
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(r.statusCode < 300 ? 'Rappel prioritaire envoyé (${d['broker_email'] ?? ''})' : 'Erreur relance HTTP ${r.statusCode}')));
      _load();
    }
  }
  String _norm(String raw) {
    final s = raw.toUpperCase().replaceAll('É', 'E').replaceAll('È', 'E').replaceAll('Ê', 'E');
    if (s.contains('PARTIEL')) return 'PARTIEL';
    if (s.contains('ANNUL') || s.contains('REJET')) return 'ANNULE';
    if (s.contains('EXECUT') || s.contains('CONFIRM') || s.contains('VALID') || s.contains('TRAIT') || s.contains('CLOTUR')) return 'EXECUTE';
    return 'EN_COURS';
  }

  Color _col(String st) => st == 'EXECUTE' ? Colors.green : st == 'PARTIEL' ? Colors.orange : st == 'ANNULE' ? Colors.red : const Color(0xFF0A192F);
  String _lbl(String st) => st == 'EXECUTE' ? 'Exécuté' : st == 'PARTIEL' ? 'Exécuté partiel' : st == 'ANNULE' ? 'Annulé' : 'En cours';

  @override
  Widget build(BuildContext context) {
    final filtered = _filter == 'TOUS' ? _orders : _orders.where((o) => _norm('${o['status'] ?? ''}') == _filter).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Ordres Envoyés au Courtier'), backgroundColor: const Color(0xFF0A192F), foregroundColor: Colors.white, actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: _load)]),
      body: Column(children: [
        SingleChildScrollView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.all(8), child: Row(children: ['TOUS', 'EN_COURS', 'EXECUTE', 'PARTIEL', 'ANNULE'].map((k) => Padding(
          padding: const EdgeInsets.only(right: 6),
          child: ChoiceChip(label: Text(k == 'TOUS' ? 'Tous (${_orders.length})' : _lbl(k)), selected: _filter == k, onSelected: (_) => setState(() => _filter = k)),
        )).toList())),
        Expanded(child: _loading ? const Center(child: CircularProgressIndicator()) : filtered.isEmpty ? const Center(child: Text('Aucun ordre dans cette catégorie.')) : ListView.builder(
          padding: const EdgeInsets.all(10),
          itemCount: filtered.length,
          itemBuilder: (_, i) {
            final o = filtered[i];
            final st = _norm('${o['status'] ?? ''}');
            final msgs = (o['messages'] is List) ? o['messages'] as List : [];
            final lastMsg = msgs.isNotEmpty ? msgs.last : null;
            return Card(child: ListTile(
              title: Text('${o['ref'] ?? ''} • ${o['broker_email'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${o['order_body'] ?? ''}', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5)),
                if (lastMsg != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text('Retour ${lastMsg['sender_role']}: ${lastMsg['message']}${lastMsg['executed_amount'] != null ? ' (${lastMsg['executed_amount']} DT)' : ''}', style: const TextStyle(color: Colors.teal, fontWeight: FontWeight.w600, fontSize: 11.5))),
                if (st == 'EN_COURS' || st == 'PARTIEL') Padding(padding: const EdgeInsets.only(top: 6), child: OutlinedButton.icon(style: OutlinedButton.styleFrom(foregroundColor: Colors.amber.shade900, side: BorderSide(color: Colors.amber.shade700), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2), visualDensity: VisualDensity.compact), onPressed: () => _remind('${o['ref'] ?? ''}'), icon: const Icon(Icons.priority_high, size: 15), label: const Text('Relancer (Priorit\u00e9)', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold)))),
              ]),
              trailing: Chip(label: Text(_lbl(st), style: const TextStyle(color: Colors.white, fontSize: 11)), backgroundColor: _col(st)),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MessagingHubScreen())),
            ));
          },
        )),
      ]),
    );
  }
}
