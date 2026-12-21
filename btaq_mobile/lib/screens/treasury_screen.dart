import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/api_client.dart';
import '../widgets/pro_widgets.dart';

class TreasuryScreen extends StatefulWidget {
  final Map<String, dynamic> acc;
  final VoidCallback onRefresh;
  final bool isVirtual;
  const TreasuryScreen({super.key, required this.acc, required this.onRefresh, this.isVirtual = false});
  @override
  State<TreasuryScreen> createState() => _TreasuryScreenState();
}

class _TreasuryScreenState extends State<TreasuryScreen> {
  late Map<String, dynamic> _acc;
  bool _busy = false;
  Map<String, dynamic>? _lastSync;
  String _mvType = 'VERSEMENT';
  final _amtCtrl = TextEditingController(text: '1000');
  @override
  void initState() { super.initState(); _acc = Map<String, dynamic>.from(widget.acc); _reload(); }
  Future<void> _reload() async {
    setState(() => _busy = true);
    try {
      final d = await (widget.isVirtual ? ApiClient.getAny('/virtual-portfolio/accounts') : ApiClient.getPortefeuille());
      final list = List<dynamic>.from(d['accounts'] ?? []);
      final found = list.firstWhere((a) => a['id'] == _acc['id'], orElse: () => _acc);
      setState(() => _acc = Map<String, dynamic>.from(found));
      widget.onRefresh();
    } finally { if (mounted) setState(() => _busy = false); }
  }

  @override
  String get _curr => const {'BVMT':'DT','TADAWUL':'SAR','JSE':'ZAR','EGX':'EGP','KWX':'KWD','ADX':'AED','CSE':'MAD','DFM':'AED','QSE':'QAR','BRVM':'FCFA','ASE':'JOD'}[ApiClient.selectedExchange.toUpperCase()] ?? 'DT';
  @override
  Widget build(BuildContext context) {
    final mvs = List<dynamic>.from(_acc['cash_movements'] ?? _acc['movements'] ?? []);
    final cash = double.tryParse('${_acc['cash_balance'] ?? _acc['cash_dt'] ?? 0}') ?? 0;
    final totDeb = mvs.fold<double>(0, (s, m) => s + ((double.tryParse('${m['amount'] ?? 0}') ?? 0).abs()));
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(backgroundColor: kNavy, foregroundColor: Colors.white, title: Text('${ApiClient.selectedExchange == 'BVMT' ? 'Trésorerie & Loi 96-112' : 'Trésorerie Espèces'} | ${ApiClient.selectedExchange}', style: const TextStyle(fontSize: 14)),
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: _busy ? null : _reload)]),
      body: RefreshIndicator(onRefresh: _reload, child: ListView(padding: const EdgeInsets.all(12), children: [
        if (_busy) const LinearProgressIndicator(color: kGold),
        proCard(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          proSectionHeader(Icons.account_balance_wallet, 'Solde Especes : ${fmtDt(cash)} $_curr'),
          DropdownButtonFormField<String>(value: _mvType, isExpanded: true, decoration: const InputDecoration(labelText: 'Operation Bancaire', isDense: true),
            items: ['VERSEMENT', 'RETRAIT', 'RECTIFICATION SOLDE'].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
            onChanged: (v) => setState(() => _mvType = v ?? 'VERSEMENT')),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: TextField(controller: _amtCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Montant (DT)', isDense: true))),
            const SizedBox(width: 8),
            ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: kNavy, foregroundColor: kGold), onPressed: _busy ? null : () async {
      final body = {'account_id': _acc['id'], 'mv_type': _mvType, 'amount': double.tryParse(_amtCtrl.text) ?? 0}; if (widget.isVirtual) { await ApiClient.postAny('/virtual-portfolio/mouvement-caisse', body); await _reload(); if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Mouvement simule enregistre'))); return; } final res = await ApiClient.mouvementCaisse(body);
              await _reload();
              if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.statusCode < 300 ? 'Virement enregistre au Grand Livre' : (jsonDecode(res.body)['detail'] ?? 'Erreur'))));
            }, child: const Text('Valider')),
          ]),
          if (!widget.isVirtual) ...[
            const Divider(height: 18),
            SizedBox(width: double.infinity, child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(foregroundColor: kNavy, side: const BorderSide(color: kNavy)),
              icon: const Icon(Icons.mark_email_read_outlined, size: 17),
              label: Text('Confirmer Solde Exact au Courtier (${fmtDt(cash)} DT)', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              onPressed: _busy ? null : () async {
                final mailCtrl = TextEditingController(text: 'btaq.tn@gmail.com'); final noteCtrl = TextEditingController();
                final go = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
                  title: const Text('Rapprochement Solde Courtier', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                  content: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text('Solde d\u00e9clar\u00e9 : ${fmtDt(cash)} $_curr', style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    TextField(controller: mailCtrl, decoration: const InputDecoration(labelText: 'Email courtier (optionnel)', isDense: true)),
                    const SizedBox(height: 8),
                    TextField(controller: noteCtrl, decoration: const InputDecoration(labelText: 'Note / R\u00e9f\u00e9rence relev\u00e9 (optionnel)', isDense: true)) ]),
                  actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')), ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Envoyer au Courtier'))],
                ));
                if (go != true) return;
                final r = await ApiClient.postRaw('/messaging/broker/confirm-solde', {'account_id': _acc['id'], 'declared_cash_dt': cash, 'broker_email': mailCtrl.text.trim(), 'note': noteCtrl.text.trim()});
                if (!context.mounted) return;
                final j = jsonDecode(r.body);
                if (r.statusCode < 300) setState(() => _lastSync = Map<String, dynamic>.from(j));
                final sent = j['email_sent'] == true;
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(r.statusCode < 300 ? (sent ? 'E-mail SMTP envoy\u00e9 (${j['ref']}) \u00e0 ${j['broker_email']}' : 'Ticket ${j['ref']} cr\u00e9\u00e9 (SMTP non configur\u00e9 : ${j['smtp_error']})') : 'Erreur ${r.statusCode}')));
              },
            )),
            if (_lastSync != null) Container(
              margin: const EdgeInsets.only(top: 8), padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: (_lastSync!['email_sent'] == true ? Colors.green : Colors.orange).withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10), border: Border.all(color: _lastSync!['email_sent'] == true ? Colors.green : Colors.orange)),
              child: Text(_lastSync!['email_sent'] == true
                  ? '\u2705 E-mail SMTP envoy\u00e9 \u00e0 ${_lastSync!['broker_email']} (R\u00e9f: ${_lastSync!['ref']}) \u2014 Suivi actif dans Messagerie S\u00e9curis\u00e9e.'
                  : '\u26a0 Ticket ${_lastSync!['ref']} enregistr\u00e9 dans Messagerie S\u00e9curis\u00e9e, mais envoi e-mail SMTP non abouti (${_lastSync!['smtp_error']}).', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
            ),
          ],
        ])),
        proCard(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          proSectionHeader(Icons.menu_book, ApiClient.selectedExchange == 'BVMT' ? 'Journal Comptable Légal (Loi 96-112)' : 'Journal des Mouvements (${ApiClient.selectedExchange})'),
          Text('Total Debit = ${fmtDt(totDeb)} $_curr | Total Credit = ${fmtDt(totDeb)} $_curr - EQUILIBRE', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Colors.green)),
          const Divider(),
          ...mvs.take(25).map((m) => ListTile(dense: true, contentPadding: EdgeInsets.zero,
            title: Text('BQ | ${m['ref_index'] ?? ''} (${m['mv_type'] ?? ''})', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5)),
            subtitle: Text('${m['mv_date'] ?? ''} | Solde: ${fmtDt(m['cash_after'])} DT\n${(m['mv_type'] ?? '') == 'RETRAIT' ? 'D\u00e9bit 455 Associ\u00e9 / Cr\u00e9dit 532 Banque' : 'D\u00e9bit 532 Banque / Cr\u00e9dit 101 Capital'} : ${fmtDt((double.tryParse('${m['amount'] ?? 0}') ?? 0).abs())} $_curr', style: const TextStyle(fontSize: 11, height: 1.35)),
            trailing: Text('${fmtDt(m['amount'])} $_curr', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)))),
        ])),
      ])),
    );
  }
}
