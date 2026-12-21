import 'dart:convert';
import 'orders_screen.dart';
import 'package:flutter/material.dart';
import '../services/api_client.dart';
import '../widgets/pro_widgets.dart';

class PositionsScreen extends StatefulWidget {
  final Map<String, dynamic> acc;
  final VoidCallback onRefresh;
  final bool isVirtual;
  const PositionsScreen({super.key, required this.acc, required this.onRefresh, this.isVirtual = false});
  @override
  State<PositionsScreen> createState() => _PositionsScreenState();
}

class _PositionsScreenState extends State<PositionsScreen> {
  late Map<String, dynamic> _acc;
  String? _selTk;
  final _qty = TextEditingController(text: '10'), _px = TextEditingController(), _mail = TextEditingController();
  bool _busy = false; final Map<String, double> _varMap = {};
  @override
  void initState() { super.initState(); _acc = Map<String, dynamic>.from(widget.acc); _mail.text = '${_acc['broker_email'] ?? ''}'; _sync(); _loadVars(); }
  Future<void> _loadVars() async { final r = await ApiClient.getOrderbook(); final items = (r['items'] as List?) ?? []; if (!mounted) return; setState(() { for (final x in items) { _varMap['${x['marketMnemo'] ?? ''}'] = numD(x['marketVarPrevClose']); } }); } void _sync() { final pos = List<Map<String, dynamic>>.from(_acc['positions'] ?? []); if (pos.isEmpty) { _selTk = null; return; } _selTk ??= '${pos.first['ticker']}'; final cur = pos.firstWhere((e) => e['ticker'] == _selTk, orElse: () => pos.first); _selTk = '${cur['ticker']}'; _qty.text = '${(cur['qty'] ?? 0).toInt()}'; _px.text = '${cur['last_price'] ?? 0}'; }
  Future<void> _reload() async { setState(() => _busy = true); final r = await ApiClient.getAny('/real-portfolio/accounts'); if (r is List) { final f = r.cast<Map<String, dynamic>>().firstWhere((e) => e['id'] == _acc['id'], orElse: () => _acc); _acc = f; _sync(); } if (mounted) setState(() => _busy = false); widget.onRefresh(); }
  String? _aiReport;
  bool _aiBusy = false;

  Future<void> _openCashDialog() async {
    final amtCtrl = TextEditingController();
    String mvType = 'VERSEMENT';
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setS) => AlertDialog(
        backgroundColor: const Color(0xFF112240),
        title: const Text('Ajuster la Tr\u00e9sorerie (DT)', style: TextStyle(color: kGold, fontSize: 15, fontWeight: FontWeight.bold)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          SegmentedButton<String>(
            segments: const [ButtonSegment(value: 'VERSEMENT', label: Text('Versement (+)')), ButtonSegment(value: 'RETRAIT', label: Text('Retrait (-)'))],
            selected: {mvType},
            onSelectionChanged: (v) => setS(() => mvType = v.first),
          ),
          const SizedBox(height: 12),
          TextField(controller: amtCtrl, keyboardType: TextInputType.numberWithOptions(decimal: true), style: TextStyle(color: Colors.white), decoration: InputDecoration(labelText: 'Montant en $_curr (ex: 500.000)', border: OutlineInputBorder())),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler', style: TextStyle(color: Colors.white60))),
          ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: kGold, foregroundColor: kNavy), onPressed: () => Navigator.pop(ctx, true), child: const Text('Valider', style: TextStyle(fontWeight: FontWeight.bold))),
        ],
      )),
    );
    final val = double.tryParse(amtCtrl.text.replaceAll(',', '.').trim()) ?? 0;
    if (ok != true || val <= 0) return;
    try {
      await ApiClient.postAny('/caisse/mouvement', {'account_id': _acc['id'], 'mv_type': mvType, 'amount': val});
      await _reload();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$mvType de ${fmtDt(val)} $_curr enregistr\u00e9.')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur caisse : $e')));
    }
  }

  Future<void> _runRealAudit() async {
    setState(() => _aiBusy = true);
    try {
      final r = await ApiClient.postAny(widget.isVirtual ? '/virtual-portfolio/ai-audit' : '/real-portfolio/ai-audit', {'account_id': _acc['id']});
      if (mounted) setState(() => _aiReport = '${r['report'] ?? 'Audit indisponible'}');
    } catch (e) {
      if (mounted) setState(() => _aiReport = 'Erreur audit : $e');
    } finally {
      if (mounted) setState(() => _aiBusy = false);
    }
  }

  Future<void> _openRealSim() async {
    final budCtrl = TextEditingController(text: '${numD(_acc['cash_balance']) > 0 ? numD(_acc['cash_balance']).toStringAsFixed(0) : '10000'}');
    String atype = ('${_acc['account_type'] ?? 'CTO'}').toUpperCase().contains('CEA') ? 'CEA' : 'CTO';
    String prof = 'Equilibre';
    int hor = 3;
    InputDecoration _simDec(String lbl) => InputDecoration(
      labelText: lbl,
      labelStyle: const TextStyle(color: kGold, fontSize: 13),
      floatingLabelBehavior: FloatingLabelBehavior.always,
      filled: true,
      fillColor: const Color(0xFF0A192F),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.white24)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: kGold)),
    );
    final ok = await showDialog<bool>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, setS) => AlertDialog(
      backgroundColor: const Color(0xFF112240),
      title: const Text('Simulateur IA ? Budget & 3 Propositions', style: TextStyle(color: kGold, fontSize: 15, fontWeight: FontWeight.bold)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        const SizedBox(height: 4),
        TextField(controller: budCtrl, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600), decoration: _simDec('Budget ? investir (DT)')),
        const SizedBox(height: 14),
        DropdownButtonFormField<String>(value: atype, dropdownColor: const Color(0xFF0A192F), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600), decoration: _simDec('Enveloppe fiscale'), items: const [DropdownMenuItem(value: 'CTO', child: Text('CTO (Compte Titres)')), DropdownMenuItem(value: 'CEA', child: Text('CEA (?pargne Actions)'))], onChanged: (v) => setS(() => atype = v ?? 'CTO')),
        const SizedBox(height: 14),
        DropdownButtonFormField<String>(value: prof, dropdownColor: const Color(0xFF0A192F), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600), decoration: _simDec('Profil capacit?'), items: const [DropdownMenuItem(value: 'Prudent', child: Text('Prudent')), DropdownMenuItem(value: 'Equilibre', child: Text('?quilibr?')), DropdownMenuItem(value: 'Dynamique', child: Text('Dynamique'))], onChanged: (v) => setS(() => prof = v ?? 'Equilibre')),
        const SizedBox(height: 14),
        DropdownButtonFormField<int>(value: hor, dropdownColor: const Color(0xFF0A192F), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600), decoration: _simDec('Horizon (ann?es)'), items: const [DropdownMenuItem(value: 1, child: Text('1 an')), DropdownMenuItem(value: 3, child: Text('3 ans')), DropdownMenuItem(value: 5, child: Text('5 ans (CEA)'))], onChanged: (v) => setS(() => hor = v ?? 3)),
      ]),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')), ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: kGold, foregroundColor: kNavy), onPressed: () => Navigator.pop(ctx, true), child: const Text('Generer 3 Propositions'))],
    )));
    if (ok != true) return;
    setState(() => _aiBusy = true);
    try {
      final r = await ApiClient.postAny('/real-portfolio/ai-simulator', {'budget': double.tryParse(budCtrl.text.replaceAll(',', '.')) ?? 10000, 'account_type': atype, 'profile': prof, 'horizon': hor});
      if (mounted) setState(() => _aiReport = '${r['report'] ?? 'Simulation indisponible'}');
    } catch (e) {
      if (mounted) setState(() => _aiReport = 'Erreur simulateur : $e');
    } finally {
      if (mounted) setState(() => _aiBusy = false);
    }
  }

  List<TextSpan> _colorizeNums(String s, bool isBold, String line) {
    final re = RegExp(r'([+-]?\d[\d,\.]*\s*(?:DT|TND|SAR|AED|%))');
    final out = <TextSpan>[];
    int last = 0;
    for (final m in re.allMatches(s)) {
      if (m.start > last) {
        out.add(TextSpan(text: s.substring(last, m.start), style: TextStyle(color: isBold ? Colors.white : Colors.white.withValues(alpha: 0.85), fontWeight: isBold ? FontWeight.bold : FontWeight.normal)));
      }
      final tok = m.group(0)!;
      final clean = tok.replaceAll(',', '').replaceAll(RegExp(r'[^0-9\.+-]'), '');
      final val = double.tryParse(clean) ?? 0.0;
      final isNeg = tok.trim().startsWith('-') || val < 0;
      final isHighRisk = tok.contains('%') && val > 35.0 && line.toLowerCase().contains('concentration');
      final col = (isNeg || isHighRisk) ? const Color(0xFFF87171) : const Color(0xFF4ADE80);
      out.add(TextSpan(text: tok, style: TextStyle(color: col, fontWeight: FontWeight.bold)));
      last = m.end;
    }
    if (last < s.length) {
      out.add(TextSpan(text: s.substring(last), style: TextStyle(color: isBold ? Colors.white : Colors.white.withValues(alpha: 0.85), fontWeight: isBold ? FontWeight.bold : FontWeight.normal)));
    }
    return out;
  }

  Widget _buildAiRichReport(String raw) {
    final lines = raw.split('\n');
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: lines.map((line) {
      final t = line.trim();
      if (t.isEmpty) return const SizedBox(height: 5);
      if (t == '---') return const Divider(color: Colors.white24, height: 14);
      if (t.startsWith('###')) {
        final h = t.replaceFirst(RegExp(r'^#+\s*'), '').replaceAll('**', '');
        return Padding(padding: const EdgeInsets.only(top: 6, bottom: 3), child: Text(h, style: TextStyle(color: kGold, fontWeight: FontWeight.bold, fontSize: t.startsWith('####') ? 12.5 : 13.5)));
      }
      final spans = <TextSpan>[];
      final parts = t.split('**');
      for (int i = 0; i < parts.length; i++) {
        final seg = parts[i].replaceAll('`', '');
        if (seg.isNotEmpty) spans.addAll(_colorizeNums(seg, i.isOdd, t));
      }
      return Padding(padding: const EdgeInsets.only(bottom: 3), child: RichText(text: TextSpan(style: const TextStyle(fontSize: 11.5, height: 1.38), children: spans)));
    }).toList());
  }

  @override
  String get _curr => const {'BVMT':'DT','TADAWUL':'SAR','JSE':'ZAR','EGX':'EGP','KWX':'KWD','ADX':'AED','CSE':'MAD','DFM':'AED','QSE':'QAR','BRVM':'FCFA','ASE':'JOD'}[ApiClient.selectedExchange.toUpperCase()] ?? 'DT';
  @override
  Widget build(BuildContext context) {
    final pos = List<Map<String, dynamic>>.from(_acc['positions'] ?? []); double totCost = 0, totGross = 0, totFees = 0, totNet = 0, totPnl = 0; for (final x in pos) { final q = numD(x['qty']), pruN = numD(x['pru_net'] ?? x['pru']), px = numD(x['last_price']), cN = numD(x['cost_net']) > 0 ? numD(x['cost_net']) : q * pruN, gV = q * px, sF = numD(x['sell_fees']), nV = numD(x['net_sell_val']) > 0 ? numD(x['net_sell_val']) : (gV - sF); totCost += cN; totGross += gV; totFees += sF; totNet += nV; totPnl += numD(x['pnl_dt']); } final totPct = totCost > 0 ? (totPnl / totCost) * 100.0 : 0.0;
    return Theme(data: ThemeData.dark(), child: Scaffold(
      backgroundColor: const Color(0xFF0A192F),
      appBar: AppBar(title: Text('Carnet Lignes D\u00e9tenues | ${_acc['account_name'] ?? ''}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: kGold)), backgroundColor: kNavy, foregroundColor: Colors.white),
      body: ListView(padding: const EdgeInsets.all(14), children: [
        Container(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: const Color(0xFF112240), borderRadius: BorderRadius.circular(14), border: Border.all(color: kGold.withValues(alpha: 0.45))), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Text('AI Agent - Pilotage Compte Reel', style: TextStyle(color: kGold, fontWeight: FontWeight.bold, fontSize: 13)),
          const SizedBox(height: 8),
          ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3A5F), foregroundColor: Colors.white), onPressed: _aiBusy ? null : _runRealAudit, icon: const Icon(Icons.health_and_safety, size: 18), label: Text(_aiBusy ? 'Analyse IA en cours...' : 'Auditer mon Compte Reel en temps reel', style: const TextStyle(fontSize: 12))),
          const SizedBox(height: 6),
          ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: kGold, foregroundColor: kNavy), onPressed: _aiBusy ? null : _openRealSim, icon: const Icon(Icons.rocket_launch, size: 18), label: const Text('Simulateur IA : Budget, Capacites & 3 Propositions', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
          if (_aiReport != null) ...[
            const SizedBox(height: 10),
            Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: const Color(0xFF0A192F), borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white24)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Rapport AI Agent', style: TextStyle(color: kGold, fontWeight: FontWeight.bold, fontSize: 12)), InkWell(onTap: () => setState(() => _aiReport = null), child: const Icon(Icons.close, color: Colors.white60, size: 16))]),
              const SizedBox(height: 6),
              _buildAiRichReport(_aiReport!),
            ])),
          ],
        ])),
        if (!widget.isVirtual) Builder(builder: (_) {
          final cash = numD(_acc['cash_dt'] ?? _acc['cash_balance']);
          final mvs = List<Map<String, dynamic>>.from(_acc['cash_movements'] ?? []).take(4).toList();
          return Container(
            margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: const Color(0xFF112240), borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFF0F766E).withValues(alpha: 0.6))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Tr\u00e9sorerie Disponible (Esp\u00e8ces)', style: TextStyle(color: Colors.white70, fontSize: 11.5)),
                  const SizedBox(height: 2),
                  Text('${fmtDt(cash)} $_curr', style: const TextStyle(color: Color(0xFF4ADE80), fontSize: 17, fontWeight: FontWeight.bold)),
                ]),
                ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F766E), foregroundColor: Colors.white), onPressed: _openCashDialog, icon: const Icon(Icons.account_balance_wallet, size: 16), label: const Text('Ajuster Caisse', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold))),
              ]),
              if (mvs.isNotEmpty) ...[
                const Divider(color: Colors.white12, height: 16),
                const Text('Derniers mouvements de tr\u00e9sorerie', style: TextStyle(color: Colors.white60, fontSize: 10.5, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                ...mvs.map((m) => Padding(padding: const EdgeInsets.symmetric(vertical: 2), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Expanded(child: Text('${m['mv_type']} (${m['mv_date']})', style: const TextStyle(color: Colors.white70, fontSize: 10.5), overflow: TextOverflow.ellipsis)),
                  Text('${fmtDt(numD(m['amount']))} $_curr  |  Solde: ${fmtDt(numD(m['cash_after']))} $_curr', style: const TextStyle(color: kGold, fontSize: 10.5, fontWeight: FontWeight.w600)),
                ]))),
              ],
            ]),
          );
        }),
        Container(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: const Color(0xFF112240), borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.white12)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (pos.isEmpty) const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Text('Aucune position d\u00e9tenue sur ce compte.', style: TextStyle(color: Colors.white60, fontSize: 12))),
          for (final g in [['ACTION', 'Actions BVMT'], ['FCP', 'Fonds Communs de Placement (FCP)'], ['SICAV / OPCVM', 'SICAV & OPCVM']]) ...() { final sub = pos.where((e) => (e['kind'] ?? 'ACTION') == g[0]).toList(); if (sub.isEmpty) return <Widget>[]; double sCost = 0, sNet = 0, sPnl = 0; for (final x in sub) { final q = numD(x['qty']), pruN = numD(x['pru_net'] ?? x['pru']), px = numD(x['last_price']), cN = numD(x['cost_net']) > 0 ? numD(x['cost_net']) : q * pruN, sF = numD(x['sell_fees']), nV = numD(x['net_sell_val']) > 0 ? numD(x['net_sell_val']) : (q * px - sF); sCost += cN; sNet += nV; sPnl += numD(x['pnl_dt']); } final sPct = sCost > 0 ? (sPnl / sCost) * 100.0 : 0.0; return <Widget>[Padding(padding: const EdgeInsets.only(top: 6, bottom: 4), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('${g[1]} (${sub.length})', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: kGold)), Text('Sous-total: ${fmtDt(sNet)} $_curr (${sPnl >= 0 ? '+' : ''}${sPct.toStringAsFixed(2)}%)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: sPnl >= 0 ? const Color(0xFF4ADE80) : const Color(0xFFF87171)))])), ...sub.map((p) { final tk = '${p['ticker'] ?? ''}'; final pnl = numD(p['pnl_dt']), pru = numD(p['pru_net'] ?? p['pru']), px = numD(p['last_price']), pct = numD(p['pnl_pct']), vj = _varMap[tk] ?? 0.0; return GestureDetector(onDoubleTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => OrdersScreen(acc: _acc, titres: const [], onRefresh: _reload, initialTicker: tk, initialKind: g[0] == 'ACTION' ? 'ACTION' : 'OPCVM'))), child: ListTile(dense: true, contentPadding: EdgeInsets.zero, title: Text('$tk (${p['qty']} ${g[0] == 'ACTION' ? 'titres' : 'parts'})', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white)), subtitle: RichText(text: TextSpan(style: const TextStyle(fontSize: 11, color: Colors.white70), children: [TextSpan(text: 'Co\u00fbt revient: ${fmtDt(pru)} | Actuel: ${fmtDt(px)} $_curr '), TextSpan(text: '(${vj >= 0 ? '+' : ''}${vj.toStringAsFixed(2)}%)', style: TextStyle(color: vj > 0 ? const Color(0xFF4ADE80) : (vj < 0 ? const Color(0xFFF87171) : Colors.white60), fontWeight: FontWeight.w600))])), trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [Text('${pct >= 0 ? '+' : ''}${pct.toStringAsFixed(2)}%', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5, color: pct >= 0 ? const Color(0xFF4ADE80) : const Color(0xFFF87171))), Text('${pnl >= 0 ? '+' : ''}${fmtDt(pnl)} $_curr', style: const TextStyle(fontSize: 10.5, color: Colors.white60))]))); }), const Divider(color: Colors.white12, height: 14)]; }(),

          if (pos.isNotEmpty) ...[const Divider(color: Colors.white24, height: 22), const Text('Synth\u00e8se Globale du Portefeuille', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: kGold)), const SizedBox(height: 8), Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Co\u00fbt de revient total (TTC)', style: TextStyle(color: Colors.white70, fontSize: 12)), Text('${fmtDt(totCost)} $_curr', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12))]), const SizedBox(height: 4), Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Valorisation brute actuelle', style: TextStyle(color: Colors.white70, fontSize: 12)), Text('${fmtDt(totGross)} $_curr', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12))]), const SizedBox(height: 4), Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Frais vente estim\u00e9s (TTC)', style: TextStyle(color: Colors.white70, fontSize: 12)), Text('-${fmtDt(totFees)} $_curr', style: const TextStyle(color: Colors.white60, fontSize: 12))]), const SizedBox(height: 4), Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Produit net estim\u00e9 vente', style: TextStyle(color: Colors.white70, fontSize: 12)), Text('${fmtDt(totNet)} $_curr', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12))]), const Divider(color: Colors.white12, height: 16), Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Plus / Moins-value nette', style: TextStyle(color: kGold, fontWeight: FontWeight.bold, fontSize: 13)), Text('${totPnl >= 0 ? '+' : ''}${fmtDt(totPnl)} $_curr (${totPct >= 0 ? '+' : ''}${totPct.toStringAsFixed(2)}%)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: totPnl >= 0 ? const Color(0xFF4ADE80) : const Color(0xFFF87171)))])], ])) ]),
    ));
  }
}
