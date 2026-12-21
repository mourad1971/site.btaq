import '../data/exchange_order_protocols.dart';
import '../widgets/pro_widgets.dart';
import 'package:flutter/material.dart';
import '../services/api_client.dart';

class ProjectionIaScreen extends StatefulWidget {
  final List<dynamic> titres;
  const ProjectionIaScreen({super.key, required this.titres});
  @override State<ProjectionIaScreen> createState() => _ProjectionIaScreenState();
}

class _ProjectionIaScreenState extends State<ProjectionIaScreen> {
  String get _curr => const {'BVMT':'DT','TADAWUL':'SAR','JSE':'ZAR','EGX':'EGP','KWX':'KWD','ADX':'AED','CSE':'MAD','DFM':'AED','QSE':'QAR','BRVM':'FCFA','ASE':'JOD'}[ApiClient.selectedExchange.toUpperCase()] ?? 'DT';
  String _tk = 'BIAT'; Map<String, String> _lblMap = {}; List<String> _allTks = []; int _hz = 15; int? _selStep; bool _ld = true; Map<String, dynamic> _d = {};
  String _extractTk(dynamic e) => (e is Map ? (e['ticker'] ?? '') : e).toString().trim();
  @override void initState() {
    super.initState();
    final ex = ApiClient.selectedExchange.toUpperCase();
    final seeds = ExchangeOrderProtocols.equities[ex];
    if (ex != 'BVMT' && seeds != null && seeds.isNotEmpty) { _tk = '${seeds.first[0]}'; }
    else if (widget.titres.isNotEmpty) { final f = _extractTk(widget.titres.first); if (f.isNotEmpty) _tk = f; }
    _loadTitres(); _load();
  }
  Future<void> _loadTitres() async {
    try {
      final m = await ApiClient.getAny('/market/exchange/${ApiClient.selectedExchange}');
      final raw = m['actions'] ?? m['items'] ?? m['equities'] ?? m['instruments'] ?? [];
      if (raw is List && raw.isNotEmpty && mounted) {
        final mp = <String, String>{};
        for (final e in raw) { if (e is Map && e['ticker'] != null) mp['${e['ticker']}'] = '${e['ticker']} \u2014 ${e['name'] ?? ''}'; }
        setState(() { _lblMap = mp; _allTks = mp.keys.toList(); if (_allTks.isNotEmpty && !_allTks.contains(_tk)) { _tk = _allTks.first; _load(); } });
      }
    } catch (_) {}
  }
  Future<void> _load() async {
    setState(() => _ld = true);
    for (int attempt = 0; attempt < 2; attempt++) {
      try {
        final r = await ApiClient.getProjection(_tk, horizon: _hz);
        if (mounted) setState(() { _d = r; _selStep = null; _ld = false; });
        return;
      } catch (_) {
        if (attempt == 0) await Future.delayed(const Duration(milliseconds: 900));
      }
    }
    if (mounted) setState(() => _ld = false);
  }
  @override
  Widget build(BuildContext context) {
    final tks = _allTks.isNotEmpty ? _allTks : (widget.titres.isNotEmpty ? widget.titres.map(_extractTk).where((e) => e.isNotEmpty).toSet().toList() : ['BIAT', 'SFBT', 'ATB', 'BH', 'STB', 'STAR', 'AB', 'PGH']);
    if (!tks.contains(_tk)) tks.insert(0, _tk);
    final crosses = (_d['crosses'] is List) ? _d['crosses'] as List : [];
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(backgroundColor: const Color(0xFF0A192F), foregroundColor: const Color(0xFFD4AF37), title: Text('Projection IA • ${ApiClient.selectedExchange}')),
      body: _ld ? const Center(child: CircularProgressIndicator()) : ListView(padding: const EdgeInsets.all(14), children: [
        Row(children: [
          Expanded(child: InkWell(onTap: () { final sorted = List<String>.from(tks)..sort((a, b) => a.compareTo(b)); String q = ''; showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: const Color(0xFF0A192F), builder: (ctx) => StatefulBuilder(builder: (ctx, setM) { final flt = sorted.where((t) => '${_lblMap[t] ?? t}'.toLowerCase().contains(q.toLowerCase())).toList(); return SizedBox(height: MediaQuery.of(ctx).size.height * 0.72, child: Padding(padding: const EdgeInsets.all(14), child: Column(children: [TextField(autofocus: true, style: const TextStyle(color: Color(0xFF0A192F), fontWeight: FontWeight.w600), cursorColor: const Color(0xFF0A192F), decoration: InputDecoration(filled: true, fillColor: Colors.white, hintText: 'Rechercher valeur ${ApiClient.selectedExchange} (A \u2192 Z)...', hintStyle: const TextStyle(color: Color(0xFF64748B)), prefixIcon: const Icon(Icons.search, color: Color(0xFF0A192F))), onChanged: (v) => setM(() => q = v)), const SizedBox(height: 8), Expanded(child: ListView.builder(itemCount: flt.length, itemBuilder: (_, i) { final t = flt[i]; return ListTile(dense: true, title: Text(_lblMap[t] ?? t, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)), onTap: () { Navigator.pop(ctx); setState(() => _tk = t); _load(); }); }))]))); })); }, child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)), child: Row(children: [const Icon(Icons.search, size: 18, color: Color(0xFF0A192F)), const SizedBox(width: 8), Expanded(child: Text(_lblMap[_tk] ?? _tk, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFF0A192F), fontWeight: FontWeight.bold))), const Icon(Icons.arrow_drop_down, color: Color(0xFF0A192F))])))),
          const SizedBox(width: 10),
          DropdownButton<int>(value: _hz, items: [5, 10, 15, 20, 30].map((h) => DropdownMenuItem(value: h, child: Text('${h}j'))).toList(), onChanged: (v) { if (v != null) { _hz = v; _load(); } }),
        ]),
        const SizedBox(height: 12),
        Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: const Color(0xFF0A192F), borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFD4AF37))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Builder(builder: (_) {
              final p16 = (_d['p16'] is List) ? (_d['p16'] as List).map((e) => numD(e)).toList() : <double>[];
              final p84 = (_d['p84'] is List) ? (_d['p84'] as List).map((e) => numD(e)).toList() : <double>[];
              final p02 = (_d['p02'] is List) ? (_d['p02'] as List).map((e) => numD(e)).toList() : <double>[];
              final p98 = (_d['p98'] is List) ? (_d['p98'] as List).map((e) => numD(e)).toList() : <double>[];
              final dr = numD(_d['drift_pct']); final vol = numD(_d['ann_vol_pct']); final hz = _d['horizon'] ?? _hz;
              final ic68 = (p16.isNotEmpty && p84.isNotEmpty) ? '[${p16.last.toStringAsFixed(2)} ; ${p84.last.toStringAsFixed(2)}]' : '-';
              final ic95 = (p02.isNotEmpty && p98.isNotEmpty) ? '[${p02.last.toStringAsFixed(2)} ; ${p98.last.toStringAsFixed(2)}]' : '-';
              return Column(children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  _kpi('Drift / j', '${dr >= 0 ? '+' : ''}${dr.toStringAsFixed(3)}%'),
                  _kpi('Volatilit\u00e9', '${vol.toStringAsFixed(1)}%'),
                  _kpi('Horizon', '$hz jours'),
                ]),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(flex: 4, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: _kpi('Score / Hausse', '${_d['score_ia'] ?? 0}/100 (${_d['prob_up'] ?? 0}%)'))),
                  const SizedBox(width: 6),
                  Expanded(flex: 5, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: _kpi('IC 68 %', ic68))),
                  const SizedBox(width: 6),
                  Expanded(flex: 5, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: _kpi('IC 95 %', ic95))),
                ]),
              ]);
            }),
            const SizedBox(height: 12),
          LayoutBuilder(builder: (ctx, bc) {
              final p50 = (_d['p50'] is List) ? (_d['p50'] as List).map((e) => numD(e)).toList() : <double>[];
              final p16 = (_d['p16'] is List) ? (_d['p16'] as List).map((e) => numD(e)).toList() : p50;
              final p84 = (_d['p84'] is List) ? (_d['p84'] as List).map((e) => numD(e)).toList() : p50;
              void pick(double dx) {
                if (p50.isEmpty) return;
                final w = (bc.maxWidth - 60.0).clamp(1.0, 9999.0);
                final idx = (((dx - 48.0) / w) * (p50.length - 1)).round().clamp(0, p50.length - 1);
                if (_selStep != idx) setState(() => _selStep = idx);
              }
              void clear() { if (_selStep != null) setState(() => _selStep = null); }
              final ok = _selStep != null && _selStep! >= 0 && _selStep! < p50.length;
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (d) => pick(d.localPosition.dx), onTapUp: (_) => clear(), onTapCancel: clear,
                onHorizontalDragUpdate: (d) => pick(d.localPosition.dx), onHorizontalDragEnd: (_) => clear(),
                child: Stack(children: [
                  SizedBox(height: 225, width: double.infinity, child: CustomPaint(painter: _ConePainter(_d, selStep: _selStep))),
                  if (ok) Positioned(top: 8, left: 52, right: 14, child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(color: const Color(0xFFFFFBEB), borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFD97706), width: 1.2)),
                    child: Text('J+${_selStep! + 1} \u2022 M\u00e9diane: ${p50[_selStep!].toStringAsFixed(2)} $_curr\nIC 68%: [${p16[_selStep!].toStringAsFixed(2)} ; ${p84[_selStep!].toStringAsFixed(2)}]', textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF1E3A8A))),
                  )),
                ]),
              );
            }),
            const SizedBox(height: 8),
            const Wrap(spacing: 12, runSpacing: 4, children: [
              Text('\u2501 Historique', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF60A5FA))),
              Text('\u2501 M\u00e9diane P50', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFFD4AF37))),
              Text('\u25a0 IC 68 %', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF34D399))),
              Text('\u25a0 IC 95 %', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF38BDF8))),
            ]),
          ])),
          const SizedBox(height: 12),
        Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Synth\u00e8se & Diagnostic IA', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0A192F))),
          const SizedBox(height: 6),
          if (_d['source_ia'] != null) Text('Source : ${_d['source_ia']}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF15803D))), _buildAiReport(_d),
        ]))),
        const SizedBox(height: 10),
        Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Scanner Golden / Death Cross (${crosses.length})', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0A192F))),
          const SizedBox(height: 6),
          if (crosses.isEmpty) const Text('Aucun croisement majeur d\u00e9tect\u00e9 sur les 15 derni\u00e8res s\u00e9ances.', style: TextStyle(fontSize: 12.5))
          else ...crosses.take(8).map((c) { final sig = '${c['signal'] ?? c['type'] ?? ''}'.toUpperCase(); final isDeath = sig.contains('DEATH'); final col = isDeath ? const Color(0xFFEF4444) : const Color(0xFF15803D); return ListTile(dense: true, contentPadding: EdgeInsets.zero, title: Row(children: [Text('${c['ticker'] ?? ''}  ', style: const TextStyle(fontWeight: FontWeight.bold)), Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: col.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(8)), child: Text(sig, style: TextStyle(color: col, fontWeight: FontWeight.bold, fontSize: 11)))]), subtitle: Text('${c['date'] ?? ''}')); }),
        ]))),
      ]),
    );
  }
  Widget _buildAiReport(Map<String, dynamic> d) {
    final secs = (d['report_sections'] is List) ? (d['report_sections'] as List) : [];
    final dc = (d['dividend_calc'] is Map) ? Map<String, dynamic>.from(d['dividend_calc']) : <String, dynamic>{};
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (dc.isNotEmpty) Container(
        margin: const EdgeInsets.only(top: 6, bottom: 10),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: const Color(0xFF0A192F).withValues(alpha: 0.05), borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFD4AF37).withValues(alpha: 0.5))),
        child: Wrap(spacing: 14, runSpacing: 8, children: [
          _divChip('Cours veille', '${dc['p_veille'] ?? '-'} $_curr'),
          _divChip('Div. brut', '${dc['d_brut'] ?? 0} $_curr'),
          _divChip('RAS (10 %)', '-${dc['ras_10'] ?? 0} $_curr'),
          _divChip('Div. net', '${dc['d_net'] ?? 0} $_curr'),
          _divChip('Ouverture P_ex', '${dc['p_ex_theo'] ?? '-'} $_curr (-${dc['drop_ex_pct'] ?? 0} %)'),
          _divChip('Rdt brut / net', '${dc['yield_brut_pct'] ?? 0} % / ${dc['yield_net_pct'] ?? 0} %'),
        ]),
      ),
      if (secs.isNotEmpty) ...secs.map((s) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${s['title'] ?? ''}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0A192F))),
          const SizedBox(height: 3),
          Text('${s['body'] ?? ''}', style: const TextStyle(fontSize: 12.5, height: 1.45, color: Color(0xFF1E293B))) ]),
      ))
      else Text([d['synthese_ia'], d['narrative']].where((e) => e != null && '$e'.trim().isNotEmpty).join('\n\n').isNotEmpty ? [d['synthese_ia'], d['narrative']].where((e) => e != null && '$e'.trim().isNotEmpty).join('\n\n') : 'Analyse probabiliste disponible.', style: const TextStyle(fontSize: 13, height: 1.4)),
    ]);
  }
  Widget _divChip(String l, String v) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(l, style: const TextStyle(fontSize: 10.5, color: Colors.black54)), Text(v, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0A192F)))]);
  Widget _kpi(String l, String v) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(l, style: const TextStyle(color: Colors.white70, fontSize: 11)), Text(v, style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold, fontSize: 16))]);
}

class _ConePainter extends CustomPainter {
  final Map<String, dynamic> d;
  final int? selStep;
  _ConePainter(this.d, {this.selStep});
  @override
  void paint(Canvas canvas, Size size) {
    final full = (d['history'] is List) ? (d['history'] as List).map((e) => numD(e is Map ? e['close'] : e)).toList() : <double>[];
    final hist = full.length > 35 ? full.sublist(full.length - 35) : full;
    final p50 = (d['p50'] is List) ? (d['p50'] as List).map((e) => numD(e)).toList() : <double>[];
    final p16 = (d['p16'] is List) ? (d['p16'] as List).map((e) => numD(e)).toList() : p50;
    final p84 = (d['p84'] is List) ? (d['p84'] as List).map((e) => numD(e)).toList() : p50;
    final p02 = (d['p02'] is List) ? (d['p02'] as List).map((e) => numD(e)).toList() : p16;
    final p98 = (d['p98'] is List) ? (d['p98'] as List).map((e) => numD(e)).toList() : p84;
    final all = [...hist, ...p02, ...p98]; final tot = hist.length + p50.length;
    if (all.length < 2 || hist.isEmpty || tot < 2) return;
    const padL = 48.0, padB = 22.0, padT = 10.0, padR = 12.0;
    final w = size.width - padL - padR, h = size.height - padT - padB;
    final mn = all.reduce((a, b) => a < b ? a : b), mx = all.reduce((a, b) => a > b ? a : b);
    final rng = (mx - mn).abs() < 1e-6 ? 1.0 : (mx - mn);
    double xAt(int k) => padL + (k / (tot - 1)) * w;
    double yAt(double v) => padT + h - ((v - mn) / rng) * h;
    final gp = Paint()..color = Colors.white24..strokeWidth = 0.8;
    void txt(String s, Offset o) { final tp = TextPainter(text: TextSpan(text: s, style: const TextStyle(color: Colors.white70, fontSize: 9.5)), textDirection: TextDirection.ltr)..layout(); tp.paint(canvas, o); }
    for (int g = 0; g <= 3; g++) { final y = padT + h * g / 3; canvas.drawLine(Offset(padL, y), Offset(padL + w, y), gp); txt((mx - rng * g / 3).toStringAsFixed(2), Offset(4, y - 6)); }
    final x0 = xAt(hist.length - 1);
    canvas.drawLine(Offset(x0, padT), Offset(x0, padT + h), Paint()..color = Colors.white54..strokeWidth = 1.0);
    txt('J-${hist.length}', Offset(padL, padT + h + 4)); txt('J0', Offset(x0 - 6, padT + h + 4)); txt('J+${p50.length}', Offset(padL + w - 22, padT + h + 4));
    void band(List<double> lo, List<double> hi, Color c) {
      if (hi.isEmpty || lo.length != hi.length) return;
      final b = Path()..moveTo(x0, yAt(hist.last));
      for (int k = 0; k < hi.length; k++) b.lineTo(xAt(hist.length + k), yAt(hi[k]));
      for (int k = lo.length - 1; k >= 0; k--) b.lineTo(xAt(hist.length + k), yAt(lo[k]));
      canvas.drawPath(b..close(), Paint()..color = c);
    }
    band(p02, p98, const Color(0xFF38BDF8).withValues(alpha: 0.22));
    band(p16, p84, const Color(0xFF34D399).withValues(alpha: 0.34));
    final ph = Path(); for (int k = 0; k < hist.length; k++) k == 0 ? ph.moveTo(xAt(k), yAt(hist[k])) : ph.lineTo(xAt(k), yAt(hist[k]));
    canvas.drawPath(ph, Paint()..color = const Color(0xFF60A5FA)..strokeWidth = 2.2..style = PaintingStyle.stroke);
    if (p50.isNotEmpty) { final pm = Path()..moveTo(x0, yAt(hist.last)); for (int k = 0; k < p50.length; k++) pm.lineTo(xAt(hist.length + k), yAt(p50[k])); canvas.drawPath(pm, Paint()..color = const Color(0xFFD4AF37)..strokeWidth = 2.5..style = PaintingStyle.stroke); }
    if (selStep != null && selStep! >= 0 && selStep! < p50.length) { final cx = xAt(hist.length + selStep!), cy = yAt(p50[selStep!]); canvas.drawLine(Offset(cx, padT), Offset(cx, padT + h), Paint()..color = const Color(0xFFD4AF37)..strokeWidth = 1.3); canvas.drawCircle(Offset(cx, cy), 4.5, Paint()..color = const Color(0xFFD4AF37)); }
  }
  @override bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
