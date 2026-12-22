import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/api_client.dart';

class MessagingHubScreen extends StatefulWidget {
  const MessagingHubScreen({super.key});
  @override
  State<MessagingHubScreen> createState() => _MessagingHubScreenState();
}

class _MessagingHubScreenState extends State<MessagingHubScreen> with SingleTickerProviderStateMixin {
  late TabController _tab;
  List _brokers = [], _tickets = [], _traders = [];
  int _unread = 0;
  bool _loading = true;
  final Map<String, TextEditingController> _replyCtrls = {};
  String _brokerFilter = 'TOUS';
  final _msgCtrl = TextEditingController(), _subCtrl = TextEditingController();
  String _cat = 'Portefeuille & Ordres', _roomEx = ApiClient.selectedExchange;

  @override
  void initState() { super.initState(); _tab = TabController(length: 3, vsync: this); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final r = await ApiClient.getRaw('/messaging/overview?exchange=$_roomEx');
      if (r.statusCode >= 300) { if (mounted) { setState(() => _loading = false); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('HTTP ${r.statusCode}: ${r.body}'))); } return; }
      final d = jsonDecode(r.body);
      if (mounted) setState(() { _unread = d['unread_total'] ?? 0; _brokers = d['broker_threads'] ?? []; _tickets = d['support_tickets'] ?? []; _traders = d['trader_messages'] ?? []; _loading = false; });
    } catch (_) { if (mounted) setState(() => _loading = false); }
  }

  Future<void> _confirmExec(String ref, int msgId, double amt) async {
    final r = await ApiClient.postRaw('/messaging/broker/$ref/confirm', {'message_id': msgId, 'executed_amount': amt});
    final d = jsonDecode(r.body);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ordre valid\u00e9 ! Tr\u00e9sorerie ajust\u00e9e (${d['delta_cash'] ?? 0}) => Solde: ${d['cash_dt']}')));
      _load();
    }
  }

  String _brokerCat(Map b) {
    final st = (b['status'] ?? '').toString().toUpperCase();
    final msgs = (b['messages'] as List?) ?? [];
    final hasPending = msgs.any((m) => m['executed_amount'] != null && ((m['is_confirmed'] ?? 0) == 0));
    if (st.contains('CONFIRM') || st.contains('VALID') || st.contains('CLOTUR')) return 'VALIDE';
    if (hasPending || st.contains('EXECUT')) return 'EXECUTE';
    return 'EN_COURS';
  }

  Widget _buildBrokerTab() {
    final filtered = _brokers.where((b) => _brokerFilter == 'TOUS' || _brokerCat(b as Map) == _brokerFilter).toList();
    final cAll = _brokers.length;
    final cRun = _brokers.where((b) => _brokerCat(b as Map) == 'EN_COURS').length;
    final cExe = _brokers.where((b) => _brokerCat(b as Map) == 'EXECUTE').length;
    final cVal = _brokers.where((b) => _brokerCat(b as Map) == 'VALIDE').length;
    final filters = [['TOUS', 'Tous ($cAll)'], ['EN_COURS', 'En cours ($cRun)'], ['EXECUTE', 'Ex\u00e9cut\u00e9 ($cExe)'], ['VALIDE', 'Valid\u00e9 ($cVal)']];
    return Column(children: [
      SingleChildScrollView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.fromLTRB(12, 10, 12, 4), child: Row(children: filters.map((f) {
        final sel = _brokerFilter == f[0];
        return Padding(padding: const EdgeInsets.only(right: 6), child: ChoiceChip(
          label: Text(f[1], style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: sel ? const Color(0xFFD4AF37) : const Color(0xFF0A192F))),
          selected: sel, selectedColor: const Color(0xFF0A192F), backgroundColor: Colors.white,
          onSelected: (_) => setState(() => _brokerFilter = f[0]),
        ));
      }).toList())),
      Expanded(child: RefreshIndicator(onRefresh: _load, child: ListView(padding: const EdgeInsets.all(12), children: filtered.isEmpty ? <Widget>[const Center(child: Padding(padding: EdgeInsets.all(24), child: Text('Aucun fil courtier dans cette cat\u00e9gorie')))] : filtered.map<Widget>((raw) {
            final b = raw as Map; final cat = _brokerCat(b); final msgs = (b['messages'] as List?) ?? [];
            Map? pendingMsg;
            for (final m in msgs) { if (m['executed_amount'] != null && ((m['is_confirmed'] ?? 0) == 0)) { pendingMsg = m as Map; break; } }
            final accent = cat == 'VALIDE' ? const Color(0xFF0F766E) : (cat == 'EXECUTE' ? const Color(0xFFB45309) : const Color(0xFF1B2E4B));
            final bgCard = cat == 'VALIDE' ? const Color(0xFFF0FDF4) : (cat == 'EXECUTE' ? const Color(0xFFFFFBEB) : Colors.white);
            final badge  = cat == 'VALIDE' ? 'Valid\u00e9 \u2022 Tr\u00e9sorerie ajust\u00e9e' : (cat == 'EXECUTE' ? 'Ex\u00e9cut\u00e9 \u2022 \u00c0 valider' : 'En cours \u2022 Attente courtier');
            return Card(color: bgCard, margin: const EdgeInsets.only(bottom: 10), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: accent.withOpacity(0.45), width: 1.3)), child: Column(children: [
              ExpansionTile(initiallyExpanded: cat == 'EXECUTE', leading: CircleAvatar(radius: 16, backgroundColor: accent.withOpacity(0.14), child: Icon(cat == 'VALIDE' ? Icons.verified : (cat == 'EXECUTE' ? Icons.price_check : Icons.schedule), color: accent, size: 18)),
                title: Text('${b['ref']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0A192F))),
                subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('${b['broker_email']}', style: const TextStyle(fontSize: 11.5)), if ('${b['order_body'] ?? ''}'.trim().isNotEmpty) Padding(padding: const EdgeInsets.only(top: 3), child: Text('${b['order_body']}'.split('\n').where((l) => l.contains('Op') || l.contains('TOTAL')).join(' | '), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF0A192F)))), const SizedBox(height: 4), Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(8)), child: Text(badge, style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.bold)))]),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [IconButton(tooltip: 'Archiver', icon: const Icon(Icons.archive_outlined, size: 18, color: Colors.blueGrey), onPressed: () async { final r = await ApiClient.postRaw('/messaging/broker/${b['ref']}/archive', {}); await _load(); if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(r.statusCode < 300 ? 'Fil archiv\u00e9.' : 'Erreur ${r.statusCode}'))); }), IconButton(tooltip: 'Supprimer', icon: const Icon(Icons.delete_outline, size: 18, color: Colors.redAccent), onPressed: () async { final r = await ApiClient.postRaw('/messaging/broker/${b['ref']}/delete', {}); await _load(); if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(r.statusCode < 300 ? 'Fil supprim\u00e9.' : 'Erreur ${r.statusCode}'))); })]),
                children: [...msgs.map((m) => ListTile(dense: true, title: Text('${m['sender_role']} : ${m['message']}', style: const TextStyle(fontSize: 12)), subtitle: m['executed_amount'] != null ? Text('Montant exact : ${(m['executed_amount'] as num).toStringAsFixed(3)} DT', style: const TextStyle(color: Color(0xFF0F766E), fontWeight: FontWeight.bold)) : null)),
                  Builder(builder: (_) {
                    final refKey = '${b['ref']}';
                    final ctrl = _replyCtrls.putIfAbsent(refKey, () => TextEditingController());
                    Future<void> sendReply() async {
                      final txt = ctrl.text.trim();
                      if (txt.isEmpty) return;
                      ctrl.clear();
                      final r = await ApiClient.postRaw('/messaging/broker/$refKey/reply', {'message': txt});
                      await _load();
                      if (!mounted) return;
                      final j = r.statusCode < 300 ? jsonDecode(r.body) : {};
                      final msg = r.statusCode < 300
                          ? (j['email_sent'] == true ? 'Message + E-mail SMTP envoy\u00e9s \u00e0 ${j['broker_email']}' : 'Message enregistr\u00e9 (SMTP: ${j['smtp_error']})')
                          : 'Erreur envoi (${r.statusCode})';
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
                    }
                    return Padding(padding: const EdgeInsets.all(8), child: Row(children: [
                      Expanded(child: TextField(controller: ctrl, onSubmitted: (_) => sendReply(), decoration: const InputDecoration(hintText: 'R\u00e9pondre au courtier...', isDense: true))),
                      IconButton(icon: const Icon(Icons.send, color: Color(0xFF0A192F)), onPressed: sendReply),
                    ]));
                  })]),
              if (pendingMsg != null) Padding(padding: const EdgeInsets.fromLTRB(12, 0, 12, 10), child: SizedBox(width: double.infinity, child: ElevatedButton.icon(icon: const Icon(Icons.account_balance_wallet, size: 16), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0A192F), foregroundColor: const Color(0xFFD4AF37)), onPressed: () => _confirmExec(b['ref'].toString(), (pendingMsg!['id'] as num).toInt(), (pendingMsg['executed_amount'] as num).toDouble()), label: Text('Valider & Restituer Tr\u00e9sorerie (${(pendingMsg['executed_amount'] as num).toStringAsFixed(3)} DT)', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold))))),
            ]));
          }).toList()))),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A192F), foregroundColor: Colors.white,
        title: Text('Messagerie S\u00e9curis\u00e9e ($_unread)', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        actions: [IconButton(tooltip: 'Archiver ex\u00e9cut\u00e9s', icon: const Icon(Icons.archive_outlined, size: 20), onPressed: () async { final r = await ApiClient.postRaw('/messaging/chat/clear?mode=executed', {}); await _load(); if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(r.statusCode < 300 ? 'Fils ex\u00e9cut\u00e9s archiv\u00e9s.' : 'Erreur ${r.statusCode}'))); }), IconButton(tooltip: 'Supprimer tous les messages', icon: const Icon(Icons.delete_sweep_outlined, size: 20), onPressed: () async { final r = await ApiClient.postRaw('/messaging/chat/clear?mode=all', {}); await _load(); if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(r.statusCode < 300 ? 'Messagerie vid\u00e9e.' : 'Erreur ${r.statusCode}'))); })],
        bottom: TabBar(controller: _tab, indicatorColor: const Color(0xFFD4AF37), labelColor: const Color(0xFFD4AF37), unselectedLabelColor: Colors.white70, tabs: const [
          Tab(text: 'Courtiers'), Tab(text: 'Support (Tickets)'), Tab(text: 'Traders'),
        ]),
      ),
      body: _loading ? const Center(child: CircularProgressIndicator()) : TabBarView(controller: _tab, children: [
        _buildBrokerTab(),
        ListView(padding: const EdgeInsets.all(12), children: [
          Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(children: [
            DropdownButton<String>(isExpanded: true, value: _cat, items: ['Portefeuille & Ordres', 'Abonnement & Paiement', 'Fiscalit\u00e9 CEA / CMF', 'Assistance Technique'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(), onChanged: (v) => setState(() => _cat = v!)),
            TextField(controller: _subCtrl, decoration: const InputDecoration(hintText: 'Sujet du ticket support...')),
            TextField(controller: _msgCtrl, decoration: const InputDecoration(hintText: 'Votre message...')),
            const SizedBox(height: 8),
            SizedBox(width: double.infinity, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0A192F), foregroundColor: const Color(0xFFD4AF37)), onPressed: () async { if (_subCtrl.text.isEmpty || _msgCtrl.text.isEmpty) return; await ApiClient.postRaw('/messaging/support/create', {'category': _cat, 'subject': _subCtrl.text, 'message': _msgCtrl.text}); _subCtrl.clear(); _msgCtrl.clear(); _load(); }, child: const Text('Ouvrir un Ticket Support'))),
          ]))),
          ..._tickets.map((t) => Card(child: ExpansionTile(
            title: Text('${t['ticket_ref']} • ${t['subject']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
            subtitle: Text('${t['category']} | Statut: ${t['status']}'),
            children: [
              ...((t['messages'] as List?) ?? []).map((m) => ListTile(dense: true, title: Text('${m['sender_name']} (${m['sender_role']})', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)), subtitle: Text('${m['message']}'))),
              Padding(padding: const EdgeInsets.all(8), child: Row(children: [
                Expanded(child: TextField(controller: _msgCtrl, decoration: const InputDecoration(hintText: 'R\u00e9pondre au ticket...', isDense: true))),
                IconButton(icon: const Icon(Icons.send, color: Color(0xFF0A192F)), onPressed: () async { if (_msgCtrl.text.trim().isEmpty) return; await ApiClient.postRaw('/messaging/support/${t['ticket_ref']}/reply', {'message': _msgCtrl.text}); _msgCtrl.clear(); _load(); }),
              ])),
            ],
          ))),
        ]),
        Column(children: [
          Container(
            width: double.infinity, color: Colors.white, padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Salle des Traders \u2022 $_roomEx', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0A192F))),
              const SizedBox(height: 6),
              Wrap(spacing: 6, runSpacing: 6, children: [
                for (final ex in ['BVMT', 'TADAWUL', 'ADX', 'DFM'])
                  ChoiceChip(
                    label: Text(ex, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: _roomEx == ex ? const Color(0xFFD4AF37) : const Color(0xFF0A192F))),
                    selected: _roomEx == ex, selectedColor: const Color(0xFF0A192F), backgroundColor: const Color(0xFFF1F5F9),
                    onSelected: (_) { setState(() => _roomEx = ex); _load(); },
                  ),
              ]),
            ]),
          ),
          Expanded(child: ListView(
            padding: const EdgeInsets.all(12),
            children: _traders.isEmpty
                ? [Center(child: Padding(padding: const EdgeInsets.all(24), child: Text('Salle $_roomEx ouverte \u2014 publiez la premi\u00e8re analyse de march\u00e9 !', style: const TextStyle(color: Color(0xFF64748B)))))]
                : _traders.map((m) => Card(child: ListTile(dense: true, title: Text('${m['username']} | ${m['exchange_code']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF0A192F))), subtitle: Text('${m['message']}'), trailing: Text('${m['created_at']}', style: const TextStyle(fontSize: 10))))).toList(),
          )),
          Padding(padding: const EdgeInsets.all(10), child: Row(children: [
            Expanded(child: TextField(controller: _msgCtrl, decoration: InputDecoration(hintText: 'Message Salle $_roomEx...', filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none)))),
            const SizedBox(width: 6),
            IconButton(icon: const Icon(Icons.send, color: Color(0xFF0A192F)), onPressed: () async { if (_msgCtrl.text.trim().isEmpty) return; await ApiClient.postRaw('/messaging/traders/send', {'exchange_code': _roomEx, 'message': _msgCtrl.text}); _msgCtrl.clear(); _load(); }),
          ])),
        ]),
      ]),
    );
  }
}
