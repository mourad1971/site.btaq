import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import '../services/api_client.dart';
import '../widgets/pro_widgets.dart';

class AnalyticsPortfolioScreen extends StatefulWidget {
  final Map<String, dynamic> acc;
  const AnalyticsPortfolioScreen({super.key, required this.acc});
  @override State<AnalyticsPortfolioScreen> createState() => _AnalyticsPortfolioScreenState();
}

class _AnalyticsPortfolioScreenState extends State<AnalyticsPortfolioScreen> {
  String get _curr => const {'BVMT':'DT','TADAWUL':'SAR','JSE':'ZAR','EGX':'EGP','KWX':'KWD','ADX':'AED','CSE':'MAD','DFM':'AED','QSE':'QAR','BRVM':'FCFA','ASE':'JOD'}[ApiClient.selectedExchange.toUpperCase()] ?? 'DT';
  List<Map<String, dynamic>> _actions = [];
  List<dynamic> _alerts = [];
  String _tk = 'BIAT', _err = '', _alertScope = 'CIBLE', _alertTk = 'BIAT', _dir = '+';
  int _days = 120; int? _selIdx;
  Map<String, dynamic>? _tech;
  final _valCtrl = TextEditingController(text: '5');
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    final held = List<dynamic>.from(widget.acc['positions'] ?? []);
    if (held.isNotEmpty) { _tk = '${held.first['ticker']}'; _alertTk = _tk; }
    _init();
  }

  Future<void> _init() async {
    try {
      final m = await ApiClient.getAny('/market/exchange/${ApiClient.selectedExchange}').catchError((_) => <String, dynamic>{});
      final al = await ApiClient.getAny('/alerts').catchError((_) => <String, dynamic>{});
      final rawL = m['actions'] ?? m['items'] ?? m['equities'] ?? []; final acts = rawL is List ? rawL.map((e) => Map<String, dynamic>.from(e)).toList() : <Map<String, dynamic>>[];
      if (mounted) setState(() { _actions = acts; if (acts.isNotEmpty && !acts.any((e) => e['ticker'] == _tk)) _tk = '${acts.first['ticker']}'; _alerts = al['alerts'] is List ? al['alerts'] : []; });
    } catch (e) { if (mounted) setState(() => _err = '$e'); }
    await _loadTech();
  }

  Future<void> _loadTech() async {
    setState(() { _loading = true; _err = ''; });
    try {
      final t = Map<String, dynamic>.from(await ApiClient.getAny('/titres/$_tk/analyse?days=$_days&exchange=${ApiClient.selectedExchange}'));
      if (mounted) setState(() { _tech = t; _selIdx = null; });
    } catch (e) { if (mounted) setState(() => _err = '$e'); }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _extractAudit() async {
    final res = await ApiClient.getAny('/titres/$_tk/audit-report?exchange=${ApiClient.selectedExchange}');
    final txt = '${res['report_text'] ?? ''}';
    if (!mounted) return;
    showDialog(context: context, builder: (_) => AlertDialog(
      title: Text('Rapport d\u0027Audit \u2014 $_tk'),
      content: SingleChildScrollView(child: SelectableText(txt, style: const TextStyle(fontFamily: 'monospace', fontSize: 11.5))),
      actions: [TextButton(onPressed: () { Clipboard.setData(ClipboardData(text: txt)); Navigator.pop(context); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Rapport d\u0027audit copi\u00e9 dans le presse-papiers'))); }, child: const Text('Copier & Fermer'))],
    ));
  }

  Future<void> _saveAlert() async {
    final targetTk = _alertScope == 'CIBLE' ? _tk : (_alertScope == 'PORTFOLIO_GLOBAL' ? 'GLOBAL_PORTEFEUILLE' : _alertTk);
    final v = double.tryParse(_valCtrl.text.replaceAll(',', '.')) ?? 5.0;
    await ApiClient.postAny('/alerts', {'scope': _alertScope, 'ticker': targetTk, 'condition_type': 'VARIATION_$_dir${v.toStringAsFixed(1)}%', 'target_value': v, 'note': '$_alertScope ($_dir$v%)'});
    final al = await ApiClient.getAny('/alerts');
    if (mounted) { setState(() => _alerts = al['alerts'] is List ? al['alerts'] : []); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Alerte $_dir$v% activ\u00e9e sur $targetTk'))); }
  }

  Future<void> _deleteAlert(dynamic id) async {
    await ApiClient.postAny('/alerts/$id/delete', {});
    final al = await ApiClient.getAny('/alerts');
    if (mounted) setState(() => _alerts = al['alerts'] is List ? al['alerts'] : []);
  }

  Future<void> _editAlert(Map<String, dynamic> a) async {
    String d = '${a['condition_type']}'.contains('-') ? '-' : '+';
    final ctrl = TextEditingController(text: '${a['target_value'] ?? 5}');
    final ok = await showDialog<bool>(context: context, builder: (_) => StatefulBuilder(builder: (ctx, setS) => AlertDialog(
      title: Text('Modifier alerte ${a['ticker']}'),
      content: Row(children: [
        DropdownButton<String>(value: d, items: const [DropdownMenuItem(value: '+', child: Text('+')), DropdownMenuItem(value: '-', child: Text('-'))], onChanged: (v) => setS(() => d = v ?? '+')),
        const SizedBox(width: 10),
        Expanded(child: TextField(controller: ctrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Seuil (%)'))),
      ]),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')), ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Enregistrer'))],
    )));
    if (ok == true) {
      final v = double.tryParse(ctrl.text.replaceAll(',', '.')) ?? 5.0;
      await ApiClient.postAny('/alerts/${a['id']}/update', {'condition_type': 'VARIATION_$d${v.toStringAsFixed(1)}%', 'target_value': v, 'note': '${a['scope']} ($d$v%)'});
      final al = await ApiClient.getAny('/alerts');
      if (mounted) setState(() => _alerts = al['alerts'] is List ? al['alerts'] : []);
    }
  }

  @override
  Widget build(BuildContext context) {
    final v = numD(_tech?['var_pct']);
    final series = _tech?['series'] is List ? (_tech!['series'] as List).map((e) => Map<String, dynamic>.from(e)).toList() : <Map<String, dynamic>>[];
    final held = List<dynamic>.from(widget.acc['positions'] ?? []);
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(backgroundColor: kNavy, foregroundColor: Colors.white, title: const Text('Analyse Technique, Audit & Alertes', style: TextStyle(fontSize: 15)), actions: [IconButton(icon: const Icon(Icons.assignment_turned_in), tooltip: 'Extraire Rapport Audit', onPressed: _tech == null ? null : _extractAudit)]),
      body: _loading && _tech == null ? const Center(child: CircularProgressIndicator()) : ListView(padding: const EdgeInsets.all(12), children: [
        if (_err.isNotEmpty) proCard(Text('Erreur: $_err', style: const TextStyle(color: Colors.red))),
        proCard(Row(children: [
          Expanded(child: InkWell(onTap: () { final sorted = List<Map<String, dynamic>>.from(_actions)..sort((a, b) => '${a['ticker']}'.compareTo('${b['ticker']}')); String q = ''; showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: const Color(0xFF0A192F), builder: (ctx) => StatefulBuilder(builder: (ctx, setM) { final flt = sorted.where((e) => '${e['ticker']} ${e['name']}'.toLowerCase().contains(q.toLowerCase())).toList(); return SizedBox(height: MediaQuery.of(ctx).size.height * 0.72, child: Padding(padding: const EdgeInsets.all(14), child: Column(children: [TextField(autofocus: true, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: 'Rechercher m\u00e9mo ou soci\u00e9t\u00e9 (A \u2192 Z)...', hintStyle: TextStyle(color: Colors.white54), prefixIcon: Icon(Icons.search, color: Color(0xFFFFD4AF37))), onChanged: (v) => setM(() => q = v)), const SizedBox(height: 8), Expanded(child: ListView.builder(itemCount: flt.length, itemBuilder: (_, i) { final e = flt[i]; return ListTile(dense: true, title: Text('${e['ticker']} \u2014 ${e['name']}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)), onTap: () { Navigator.pop(ctx); setState(() => _tk = '${e['ticker']}'); _loadTech(); }); }))]))); })); }, child: Row(children: [const Icon(Icons.search, size: 16, color: Color(0xFFFFD4AF37)), const SizedBox(width: 6), Expanded(child: Text(_actions.firstWhere((e) => '${e['ticker']}' == _tk, orElse: () => {'ticker': _tk, 'name': ''})['name'].toString().isNotEmpty ? '$_tk \u2014 ${_actions.firstWhere((e) => '${e['ticker']}' == _tk)['name']}' : _tk, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13))), const Icon(Icons.arrow_drop_down)]))),
          const SizedBox(width: 8),
          SizedBox(width: 90, child: DropdownButton<int>(isExpanded: true, underline: const SizedBox(), value: _days, items: const [DropdownMenuItem(value: 60, child: Text('3M')), DropdownMenuItem(value: 120, child: Text('6M')), DropdownMenuItem(value: 252, child: Text('1A'))], onChanged: (d) { setState(() => _days = d ?? 120); _loadTech(); })),
        ])),
        if (_tech != null) ...[
          proBanner('${_tech!['ticker']} \u2014 ${_tech!['name']}', 'Secteur: ${_tech!['sector']} \u2022 Signal: ${_tech!['signal']} (${v >= 0 ? '+' : ''}$v %)'),
          Row(children: [
            Expanded(child: proKpiCard('Cours Actuel', '${_tech!['price']} $_curr', 'Bas 52s: ${_tech!['low_52w']}', badgeColor: const Color(0xFF0A192F))),
            const SizedBox(width: 8),
            Expanded(child: proKpiCard('Plus Haut 52 sem.', '${_tech!['high_52w']} $_curr', 'Couloir: ${_tech!['couloir_pct']} %', badgeColor: const Color(0xFF0A192F))),
          ]),
          Row(children: [
            Expanded(child: proKpiCard('RSI (14)', '${_tech!['rsi14']}', 'Zone 30 / 70', badgeColor: const Color(0xFF0A192F))),
            const SizedBox(width: 8),
            Expanded(child: proKpiCard('MACD / ATR(14)', '${_tech!['macd']}', 'ATR: ${_tech!['atr14']} $_curr', badgeColor: const Color(0xFF15803D))),
          ]),
          if (series.length >= 2) proCard(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Expanded(child: proSectionHeader(Icons.ssid_chart, '${_tech!['ticker']} \u2014 Cours, MM20 & MM50', color: const Color(0xFF0A192F))),
              OutlinedButton.icon(onPressed: _extractAudit, icon: const Icon(Icons.download, size: 15), label: const Text('Audit', style: TextStyle(fontSize: 11))),
            ]),
            const SizedBox(height: 6),
            LayoutBuilder(builder: (ctx, bc) {
                            void pick(double dx) {
                              const padL = 48.0, padR = 12.0;
                              final w = (bc.maxWidth - padL - padR).clamp(1.0, 9999.0);
                              final idx = (((dx - padL) / w) * (series.length - 1)).round().clamp(0, series.length - 1);
                              if (_selIdx != idx) setState(() => _selIdx = idx);
                            }
                            void clear() { if (_selIdx != null) setState(() => _selIdx = null); }
                            final pt = (_selIdx != null && _selIdx! >= 0 && _selIdx! < series.length) ? series[_selIdx!] : null;
                            return GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTapDown: (d) => pick(d.localPosition.dx),
                              onTapUp: (_) => clear(),
                              onTapCancel: clear,
                              onHorizontalDragStart: (d) => pick(d.localPosition.dx),
                              onHorizontalDragUpdate: (d) => pick(d.localPosition.dx),
                              onHorizontalDragEnd: (_) => clear(),
                              child: Stack(children: [
                                SizedBox(height: 235, width: double.infinity, child: CustomPaint(painter: _TechChartPainter(series, selIdx: _selIdx))),
                                if (pt != null)
                                  Positioned(
                                    top: 8, left: 54, right: 16,
                                    child: Center(
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFFFBEB),
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(color: const Color(0xFFD97706), width: 1.2),
                                          boxShadow: const [BoxShadow(color: Color(0x1F1D4ED8), blurRadius: 8, offset: Offset(0, 3))],
                                        ),
                                        child: Text(
                                          '${pt['date']}  \u2022  Cours: ${pt['close']} $_curr\nMM20: ${pt['sma20'] ?? '-'}  \u2022  MM50: ${pt['sma50'] ?? '-'}',
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF1E3A8A)),
                                        ),
                                      ),
                                    ),
                                  ),
                              ]),
                            );
                          }),
                          const SizedBox(height: 6),
                          const Wrap(spacing: 12, runSpacing: 4, children: [
                            Text('\u2501 Cl\u00f4ture', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF1D4ED8))),
                            Text('\u2501 MM20', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF10B981))),
                            Text('\u2501 MM50', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFFD97706))),
                            Text('\u25a0 Bollinger (20,2)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0EA5E9))),
                          ]),
                        ])),
                  proCard(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            proSectionHeader(Icons.notifications_active, 'Surveillance & Programmation Alertes', color: const Color(0xFF0A192F)),
            DropdownButton<String>(isExpanded: true, underline: const SizedBox(), value: _alertScope, items: [
              DropdownMenuItem(value: 'CIBLE', child: Text('Titre cible suivi ($_tk)')),
              const DropdownMenuItem(value: 'PORTFOLIO_GLOBAL', child: Text('Portefeuille d\u00e9tenu \u2014 Alerte Globale')),
              const DropdownMenuItem(value: 'PORTFOLIO_PERSO', child: Text('Portefeuille d\u00e9tenu \u2014 Par titre')),
            ], onChanged: (val) => setState(() => _alertScope = val ?? 'CIBLE')),
            if (_alertScope == 'PORTFOLIO_PERSO') DropdownButton<String>(isExpanded: true, underline: const SizedBox(), value: held.any((p) => '${p['ticker']}' == _alertTk) ? _alertTk : null, items: held.map((p) => DropdownMenuItem(value: '${p['ticker']}', child: Text('${p['ticker']} (${p['qty']} titres)'))).toList(), onChanged: (val) => setState(() => _alertTk = val ?? _alertTk)),
            const SizedBox(height: 8),
            Row(children: [
              SizedBox(width: 75, child: DropdownButton<String>(isExpanded: true, underline: const SizedBox(), value: _dir, items: const [DropdownMenuItem(value: '+', child: Text('+ %')), DropdownMenuItem(value: '-', child: Text('- %'))], onChanged: (val) => setState(() => _dir = val ?? '+'))),
              const SizedBox(width: 8),
              Expanded(child: TextField(controller: _valCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Seuil variation (%)'))),
              const SizedBox(width: 8),
              ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: kNavy, foregroundColor: kGold), onPressed: _saveAlert, child: const Text('Activer')),
            ]),
            ..._alerts.take(8).map((a) => Padding(padding: const EdgeInsets.only(top: 6), child: Row(children: [
            Expanded(child: Text('\u2022 [${a['scope']}] ${a['ticker']} : ${a['condition_type']} (${a['status']})', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: '${a['condition_type']}'.contains('-') ? kNeg : kPos))),
            IconButton(constraints: const BoxConstraints(), padding: const EdgeInsets.symmetric(horizontal: 6), icon: const Icon(Icons.edit, size: 16, color: Color(0xFF0A192F)), tooltip: 'Modifier', onPressed: () => _editAlert(Map<String, dynamic>.from(a))),
            IconButton(constraints: const BoxConstraints(), padding: EdgeInsets.zero, icon: const Icon(Icons.delete_outline, size: 17, color: Colors.red), tooltip: 'Supprimer', onPressed: () => _deleteAlert(a['id'])),
          ]))),
          ])),
        ] ]),
    );
  }
}


class _TechChartPainter extends CustomPainter {
  final List<Map<String, dynamic>> s;
  final int? selIdx;
  _TechChartPainter(this.s, {this.selIdx});
  @override
  void paint(Canvas canvas, Size size) {
    final closes = s.map((r) => (r['close'] is num) ? (r['close'] as num).toDouble() : 0.0).toList();
    final bbU = List<double?>.filled(s.length, null), bbL = List<double?>.filled(s.length, null);
    for (int i = 1; i < s.length; i++) {
      final st = i >= 19 ? i - 19 : 0; final cnt = (i - st + 1).toDouble();
      double sum = 0; for (int j = st; j <= i; j++) sum += closes[j];
      final mean = sum / cnt; double sq = 0;
      for (int j = st; j <= i; j++) sq += (closes[j] - mean) * (closes[j] - mean);
      final sd = math.sqrt(sq / cnt); bbU[i] = mean + 2.0 * sd; bbL[i] = mean - 2.0 * sd;
    }
    final vals = <double>[...closes];
    for (int i = 0; i < s.length; i++) {
      for (final k in ['sma20', 'sma50']) { if (s[i][k] is num) vals.add((s[i][k] as num).toDouble()); }
      if (bbU[i] != null) vals.add(bbU[i]!); if (bbL[i] != null) vals.add(bbL[i]!);
    }
    if (vals.isEmpty) return;
    final rr = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(12));
    canvas.drawRRect(rr, Paint()..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFEFF6FF), Color(0xFFF0FDF4), Color(0xFFFEFCE8)]).createShader(Offset.zero & size));
    canvas.drawRRect(rr, Paint()..color = const Color(0xFFBFDBFE)..style = PaintingStyle.stroke..strokeWidth = 1.1);
    const padL = 48.0, padB = 24.0, padT = 12.0, padR = 12.0;
    final w = size.width - padL - padR, h = size.height - padT - padB;
    final mn = vals.reduce((a, b) => a < b ? a : b), mx = vals.reduce((a, b) => a > b ? a : b);
    final span = (mx - mn) == 0 ? 1.0 : (mx - mn);
    final gridP = Paint()..color = const Color(0xFFCBD5E1).withValues(alpha: 0.45)..strokeWidth = 0.8;
    void txt(String t, Offset o) { final tp = TextPainter(text: TextSpan(text: t, style: const TextStyle(color: Color(0xFF1E3A8A), fontSize: 9.5, fontWeight: FontWeight.w500)), textDirection: TextDirection.ltr)..layout(); tp.paint(canvas, o); }
    for (int g = 0; g <= 3; g++) { final y = padT + h * g / 3; canvas.drawLine(Offset(padL, y), Offset(padL + w, y), gridP); txt((mx - span * g / 3).toStringAsFixed(2), Offset(6, y - 6)); }
    for (final idx in [0, s.length ~/ 4, s.length ~/ 2, (s.length * 3) ~/ 4, s.length - 1]) {
      final x = padL + (idx / (s.length - 1)) * w; canvas.drawLine(Offset(x, padT), Offset(x, padT + h), gridP);
      final d = '${s[idx]['date'] ?? ''}'; if (d.length >= 10) txt(d.substring(5), Offset((x - 14).clamp(padL, padL + w - 28), padT + h + 5));
    }
    final bandPath = Path(); bool firstB = true;
    for (int i = 0; i < s.length; i++) { if (bbU[i] == null) continue; final x = padL + i / (s.length - 1) * w, y = padT + h - ((bbU[i]! - mn) / span * h); if (firstB) { bandPath.moveTo(x, y); firstB = false; } else { bandPath.lineTo(x, y); } }
    for (int i = s.length - 1; i >= 0; i--) { if (bbL[i] == null) continue; final x = padL + i / (s.length - 1) * w, y = padT + h - ((bbL[i]! - mn) / span * h); bandPath.lineTo(x, y); }
    bandPath.close(); canvas.drawPath(bandPath, Paint()..color = const Color(0x1610B981)..style = PaintingStyle.fill);
    void drawArr(List<double?> arr, Color col, double sw) {
      final p = Paint()..color = col..strokeWidth = sw..style = PaintingStyle.stroke; final path = Path(); bool st = false;
      for (int i = 0; i < s.length; i++) { if (arr[i] == null) continue; final x = padL + i / (s.length - 1) * w, y = padT + h - ((arr[i]! - mn) / span * h); if (!st) { path.moveTo(x, y); st = true; } else { path.lineTo(x, y); } }
      canvas.drawPath(path, p);
    }
    drawArr(bbU, const Color(0xFF38BDF8), 1.0); drawArr(bbL, const Color(0xFF38BDF8), 1.0);
    drawArr(s.map((r) => r['sma50'] is num ? (r['sma50'] as num).toDouble() : null).toList(), const Color(0xFFD97706), 1.9);
    drawArr(s.map((r) => r['sma20'] is num ? (r['sma20'] as num).toDouble() : null).toList(), const Color(0xFF10B981), 1.9);
    drawArr(closes.map((v) => v as double?).toList(), const Color(0xFF1D4ED8), 2.3);
    if (selIdx != null && selIdx! >= 0 && selIdx! < s.length) {
      final cx = padL + selIdx! / (s.length - 1) * w, cy = padT + h - ((closes[selIdx!] - mn) / span * h);
      canvas.drawLine(Offset(cx, padT), Offset(cx, padT + h), Paint()..color = const Color(0xFFD97706)..strokeWidth = 1.3);
      canvas.drawCircle(Offset(cx, cy), 5.0, Paint()..color = const Color(0xFFD97706));
      canvas.drawCircle(Offset(cx, cy), 2.2, Paint()..color = Colors.white);
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
