import '../data/exchange_order_protocols.dart';
import 'broker_orders_screen.dart';
import 'broker_order_ticket_screen.dart';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_client.dart';
import '../widgets/pro_widgets.dart';

class OrdersScreen extends StatefulWidget {
  final Map<String, dynamic> acc;
  final List<dynamic> titres;
  final Future<void> Function() onRefresh;
  final bool isVirtual;
  final String? initialTicker;
  final String initialKind;
  const OrdersScreen({super.key, required this.acc, required this.titres, required this.onRefresh, this.isVirtual = false, this.initialTicker, this.initialKind = 'ACTION'});
  @override State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  static const _bg = Color(0xFF0A192F), _card = Color(0xFF161A1E), _inp = Color(0xFF1E2329), _bid = Color(0xFF0ECB81), _ask = Color(0xFFF6465D), _mut = Color(0xFF848E9C);
  late Map<String, dynamic> _acc;
  Map<String, dynamic> _me = {};
  static final Map<String, List<Map<String, dynamic>>> _exCache = {};
  List<Map<String, dynamic>> _inst = [], _asks = [], _bids = [];
  List<double> _hist = [];
  String _ex = ExchangeOrderProtocols.normalize(ExchangeOrderProtocols.activeExchange.value);
  Map<String, dynamic> get _proto => ExchangeOrderProtocols.protocols[_ex] ?? ExchangeOrderProtocols.protocols['BVMT']!;
  String get _sym => '${_proto['sym'] ?? 'DT'}';
  int get _dec => (_proto['dec'] as int?) ?? 3;
  List<List<String>> get _ordList => (_proto['orders'] as List).map((e) => List<String>.from(e)).toList();
  String _kind = 'ACTION', _ticker = '', _side = 'ACHAT', _modality = 'COURS LIMITE';
  String _tf = '15J', _devId = 'BTAQ-DEV';
  double _pct = 0, _varPct = 0, _lastPx = 0;
  bool _busy = false, _showMm20 = true, _showMm50 = true, _showBb = true;
  String _bookMode = 'EMPTY', _bookTime = '';
  double _sMin = 0, _sMax = 0;
  int _avgVol20 = 0, _utc10Qty = 0;
  Map<String, dynamic>? _sim;
  final _qty = TextEditingController(text: '10'), _px = TextEditingController(), _stopPx = TextEditingController();
  String _validity = 'Jour';
  String get _modUp => _modality.toUpperCase();
  bool get _isStopLimit => _modUp.contains('PLAGE') || _modUp.contains('STOP_LIMIT') || _modUp.contains('CONDITIONAL');
  bool get _isStopOnly => !_isStopLimit && (_modUp.contains('SEUIL') || _modUp.contains('STOP'));
  bool get _isFok => _modUp.contains('FOK') || _modUp.contains('IOC');
  double get _stopVal => double.tryParse(_stopPx.text.replaceAll(',', '.')) ?? 0.0;
  String _fmtPx(double v) => v.toStringAsFixed(_dec);
  String _modRule() {
    if (_isMkt) return 'Ex\u00e9cution imm\u00e9diate sans plafond sur les meilleures limites ($_ex).';
    if (_isStopLimit) return 'D\u00e9clench\u00e9 au Seuil Stop (${_fmtPx(_stopVal)} $_sym), ex\u00e9cut\u00e9 jusqu\u0027\u00e0 la Limite.';
    if (_isStopOnly) return 'D\u00e9clench\u00e9 au Seuil Stop (${_fmtPx(_stopVal)} $_sym), puis ex\u00e9cut\u00e9 Au March\u00e9.';
    if (_isFok) return 'Tout ou Rien (FOK) : ex\u00e9cution int\u00e9grale imm\u00e9diate ou annulation.';
    return 'Ex\u00e9cution au prix limite (${_fmtPx(_curPx)} $_sym) ou mieux (Validit\u00e9 : $_validity).';
  }
  final _brokerMail = TextEditingController(text: 'ordres@tunisievaleurs.com');
  void _onExChanged() { final v = ExchangeOrderProtocols.normalize(ExchangeOrderProtocols.activeExchange.value); if (mounted && v != _ex) { ApiClient.selectedExchange = v; setState(() { _ex = v; _acc = {}; _hist = []; _modality = _ordList.first[0]; _ticker = ''; _loadInst(); }); _loadExAcc(); } }
  @override void dispose() { ExchangeOrderProtocols.activeExchange.removeListener(_onExChanged); super.dispose(); }
  @override void initState() { super.initState(); ExchangeOrderProtocols.activeExchange.addListener(_onExChanged); _ex = ExchangeOrderProtocols.normalize(ExchangeOrderProtocols.activeExchange.value); ExchangeOrderProtocols.activeExchange.value = _ex; ApiClient.selectedExchange = _ex; _modality = _ordList.first[0]; _kind = widget.initialKind;
    if ((widget.initialTicker ?? '').isNotEmpty) _ticker = widget.initialTicker!;
    _acc = _ex == 'BVMT' ? Map<String, dynamic>.from(widget.acc) : <String, dynamic>{}; _loadInst(); _loadExAcc(); _reload(); }
  String _dt3(num v) { final s = v.toStringAsFixed(_dec).split('.');
    final ip = s[0].replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]} ');
    return '$ip.${s[1]}'; }
  double _tick(double x) => x < 2 ? 0.001 : (x < 10 ? 0.005 : (x < 50 ? 0.01 : (x < 100 ? 0.05 : 0.1)));
  void _stepPx(int d) { final c = double.tryParse(_px.text) ?? _lastPx;
    final n = (c + d * _tick(c > 0 ? c : 1.0)).clamp(0.001, 999999.0);
    setState(() { _px.text = n.toStringAsFixed(_dec); }); }
  bool get _isMkt => _modality == 'AU MARCHE' || _modality == 'MEILLEURE LIMITE' || _modality == 'MARKET';
  Future<void> _loadExAcc() async {
    final r = await ApiClient.getAny('/comptes');
    final list = (r is Map && r['accounts'] is List) ? r['accounts'] as List : [];
    if (mounted) setState(() => _acc = list.isNotEmpty ? Map<String, dynamic>.from(list.first) : <String, dynamic>{});
  }
  Future<void> _loadInst() async {
    if (_ex != 'BVMT') {
      _kind = 'ACTION';
      final seeds = (ExchangeOrderProtocols.equities[_ex] ?? []).map((e) => {'ticker': e[0], 'name': e[1], 'price': e[2], 'var_pct': e[3], 'kind': 'ACTION'}).toList();
      if (mounted) setState(() { _inst = List<Map<String, dynamic>>.from(seeds); _syncPx(); });
      if (_exCache[_ex]?.isNotEmpty == true && mounted) { setState(() { _inst = List<Map<String, dynamic>>.from(_exCache[_ex]!); _syncPx(); }); }
      var exRes = await ApiClient.getAny('/market/exchange/$_ex').catchError((_) => <String, dynamic>{});
      if (exRes is! Map || exRes['equities'] is! List || (exRes['equities'] as List).isEmpty) {
        await Future.delayed(const Duration(milliseconds: 800));
        exRes = await ApiClient.getAny('/market/exchange/$_ex').catchError((_) => <String, dynamic>{});
      }
      if (exRes is Map && exRes['equities'] is List && (exRes['equities'] as List).isNotEmpty && mounted) {
        final live = (exRes['equities'] as List).map((e) => {'ticker': e['ticker'], 'name': e['name'], 'price': e['last'], 'var_pct': e['change_pct'], 'volume': e['volume'] ?? 0, 'kind': 'ACTION'}).toList();
        _exCache[_ex] = live;
        setState(() { _inst = List<Map<String, dynamic>>.from(live); _syncPx(); });
      }
      return;
    }
    final m = await ApiClient.getAny('/market/instruments').catchError((_) => <String, dynamic>{});
    final me = await ApiClient.getAuthMe().catchError((_) => <String, dynamic>{});
    final prefs = await SharedPreferences.getInstance();
    var did = prefs.getString('btaq_device_id') ?? '';
    if (did.isEmpty) { did = 'BTAQ-${DateTime.now().millisecondsSinceEpoch.toRadixString(36).toUpperCase()}';
      await prefs.setString('btaq_device_id', did); }
    final eq = (m['actions'] is List ? m['actions'] as List : []).map((e) =>
      {...Map<String, dynamic>.from(e), 'kind': 'ACTION', 'name': e['name'] ?? e['label'] ?? e['ticker']});
    final op = (m['opcvm'] is List ? m['opcvm'] as List : []).map((e) =>
      {...Map<String, dynamic>.from(e), 'kind': 'OPCVM', 'name': e['label'] ?? e['name'] ?? e['ticker']});
    if (mounted) setState(() { _inst = <Map<String, dynamic>>[...eq, ...op]; _me = me; _devId = did; _syncPx(); _reload(); });
  }
  void _syncPx() {
    final list = _inst.where((e) => e['kind'] == _kind).toList(); if (list.isEmpty) return;
    if (!list.any((e) => e['ticker'] == _ticker)) { const phares = ['BIAT','SFBT','ATTIJARI','BT','DELICE','POULINA','AMEN','SAH','2222.SR','1120.SR','1180.SR','FAB.AD','IHC.AD','EMAAR.DU','DIB.DU']; final defIt = list.firstWhere((e) => phares.contains('${e['ticker']}'.toUpperCase()), orElse: () => list.first); _ticker = '${defIt['ticker']}'; }
    final cur = list.firstWhere((e) => e['ticker'] == _ticker);
    _lastPx = double.tryParse('${cur['price']}') ?? 0; _varPct = double.tryParse('${cur['var_pct']}') ?? 0;
    _px.text = _lastPx.toStringAsFixed(_dec); _loadDepth();
  }
  Future<void> _loadDepth() async {
    if (_ticker.isEmpty) return;
    final ob = await ApiClient.getAny('/market/orderbook?ticker=$_ticker&exchange=$_ex').catchError((_) => <String, dynamic>{});
    final an = await ApiClient.getAny('/titres/$_ticker/analyse?exchange=$_ex').catchError((_) => <String, dynamic>{});
    final items = ob['items'] is List ? ob['items'] as List : [];
    final it = items.isNotEmpty && items.first is Map ? Map<String, dynamic>.from(items.first as Map) : <String, dynamic>{};
    final b1 = double.tryParse('${it['marketBidPrice'] ?? 0}') ?? 0.0, a1 = double.tryParse('${it['marketAskPrice'] ?? 0}') ?? 0.0;
    final bq1 = int.tryParse('${it['marketBidVol'] ?? 0}') ?? 0, aq1 = int.tryParse('${it['marketAskVol'] ?? 0}') ?? 0;
    final bo1 = int.tryParse('${it['marketOrdA'] ?? 1}') ?? 1, ao1 = int.tryParse('${it['marketOrdV'] ?? 1}') ?? 1;
    final step = _ex == 'BVMT' ? 0.01 : 0.05;
    final rA = (ob['asks'] is List && (ob['asks'] as List).isNotEmpty) ? ob['asks'] as List : (a1 > 0 ? List.generate(5, (i) => {'price': (a1 + i * step).toStringAsFixed(_dec), 'qty': aq1 > 0 ? (aq1 / (i + 1)).ceil() : (500 / (i + 1)).ceil(), 'ord': i == 0 ? ao1 : 1}) : []);
    final rB = (ob['bids'] is List && (ob['bids'] as List).isNotEmpty) ? ob['bids'] as List : (b1 > 0 ? List.generate(5, (i) => {'price': (b1 - i * step).toStringAsFixed(_dec), 'qty': bq1 > 0 ? (bq1 / (i + 1)).ceil() : (500 / (i + 1)).ceil(), 'ord': i == 0 ? bo1 : 1}) : []);
    final h = (an['history'] is List ? an['history'] as List : []).map((e) =>
      double.tryParse(e is Map ? '${e['close'] ?? e['price']}' : '$e') ?? 0.0).where((v) => v > 0).toList();
    if (mounted) setState(() {
      _bookMode = '${ob['mode'] ?? ((rA.isNotEmpty || rB.isNotEmpty) ? 'BOOK_5L' : 'EMPTY')}';
      _bookTime = '${ob['captured_at'] ?? ''}';
      _sMin = double.tryParse('${ob['static_min'] ?? 0}') ?? 0;
      _sMax = double.tryParse('${ob['static_max'] ?? 0}') ?? 0;
      _avgVol20 = int.tryParse('${an['avg_vol_20'] ?? 0}') ?? 0;
      _utc10Qty = int.tryParse('${an['utc_10_qty'] ?? 0}') ?? 0;
      _asks = rA.map((e) => Map<String, dynamic>.from(e)).toList();
      _bids = rB.map((e) => Map<String, dynamic>.from(e)).toList();
      _hist = h;
    });
  }

  bool get _hasAcc => _acc.isNotEmpty && _acc['id'] != null;
  double get _cash => !_hasAcc ? 0.0 : double.tryParse('${_acc['cash_dt'] ?? _acc['cash_balance'] ?? 0}') ?? 0;
  double get _curPx => double.tryParse(_px.text) ?? _lastPx; double get _feeRate => _kind == 'OPCVM' ? 0.0 : (_ex == 'BVMT' ? ((double.tryParse('${_acc['broker_pct'] ?? 0.8}') ?? 0.8) / 100.0) : ((_proto['feePct'] as num).toDouble() / 100.0));
  int get _maxQty { if (_side == 'ACHAT') return _curPx > 0 ? (_cash / (_curPx * (1.0 + _feeRate))).floor().clamp(0, 9999999) : 0; final pos = List<dynamic>.from(_acc['positions'] ?? []).where((e) => e['ticker'] == _ticker).toList(); return pos.isNotEmpty ? (double.tryParse('${pos.first['qty'] ?? 0}') ?? 0).floor().clamp(0, 9999999) : 0; }



  void _pickInst(List<Map<String, dynamic>> list) { String q = '', sort = 'VAR'; bool kick = false; showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: _card, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(14))), builder: (ctx) => StatefulBuilder(builder: (ctx, setM) { final live = _inst.where((e) => e['kind'] == _kind).toList(); final base = live.isNotEmpty ? live : list; if (!kick && _ex != 'BVMT' && base.length <= 15) { kick = true; _loadInst().then((_) { if (ctx.mounted) setM(() {}); }); } if (base.length <= 15) { Future.delayed(const Duration(milliseconds: 400), () { if (ctx.mounted) setM(() {}); }); }
      final flt = base.where((e) { final s = q.trim().toLowerCase(); return s.isEmpty || '${e['ticker']}'.toLowerCase().contains(s) || '${e['name']}'.toLowerCase().contains(s); }).toList(); flt.sort((a, b) => sort == 'VAR' ? numD(b['var_pct']).compareTo(numD(a['var_pct'])) : (sort == 'VOL' ? numD(b['volume']).compareTo(numD(a['volume'])) : '${a['ticker']}'.compareTo('${b['ticker']}'))); return SizedBox(height: MediaQuery.of(ctx).size.height * 0.75, child: Padding(padding: const EdgeInsets.all(12), child: Column(children: [TextField(autofocus: true, style: const TextStyle(color: Colors.white, fontSize: 13), decoration: InputDecoration(hintText: 'Rechercher parmi ${base.length} soci\u00e9t\u00e9s cot\u00e9es...', hintStyle: const TextStyle(color: Colors.white54), prefixIcon: const Icon(Icons.search, color: kGold), filled: true, fillColor: _inp, isDense: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none)), onChanged: (v) => setM(() => q = v)), const SizedBox(height: 8), Row(children: [for (final m in [['VAR', 'Variation %'], ['VOL', 'Volume'], ['AZ', 'A - Z']]) Padding(padding: const EdgeInsets.only(right: 6), child: ChoiceChip(label: Text(m[1], style: TextStyle(fontSize: 11, color: sort == m[0] ? Colors.black : Colors.white)), selected: sort == m[0], selectedColor: kGold, backgroundColor: _inp, onSelected: (_) => setM(() => sort = m[0])))]), const SizedBox(height: 6), Expanded(child: ListView.builder(itemCount: flt.length, itemBuilder: (_, i) { final e = flt[i]; final vp = numD(e['var_pct']); return ListTile(dense: true, onTap: () { setState(() { _ticker = '${e['ticker']}'; _syncPx(); }); Navigator.pop(ctx); }, title: Text('${e['ticker']} \u2014 ${e['name']}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12.5)), subtitle: Text('Cours: ${fmtDt(numD(e['price']))} $_sym \u2022 Vol: ${numD(e['volume']).toInt()}', style: const TextStyle(color: Colors.white60, fontSize: 11)), trailing: Text('${vp >= 0 ? '+' : ''}${vp.toStringAsFixed(2)}%', style: TextStyle(color: vp >= 0 ? _bid : _ask, fontWeight: FontWeight.bold, fontSize: 12))); }))]))); })); }
  void _applyPct(double v) => setState(() { _pct = v; _qty.text = '${(_maxQty * v).floor().clamp(0, 999999)}'; });
  Future<void> _reload() async { setState(() => _busy = true); try { await widget.onRefresh(); final d = await (widget.isVirtual ? ApiClient.getAny('/comptes') : ApiClient.getPortefeuille()); final l = List<dynamic>.from(d['accounts'] ?? []); final f = l.isEmpty ? <String, dynamic>{} : l.firstWhere((a) => a['id'] == _acc['id'], orElse: () => l.first); if (mounted) setState(() => _acc = Map<String, dynamic>.from(f)); } catch (_) {} finally { if (mounted) setState(() => _busy = false); } }
  void _showTicket(Map<String, dynamic> o) {
    final donneur = '${_me['full_name'] ?? _me['username'] ?? 'Client BVMT'} (@${_me['username'] ?? ''})';
    final sig = 'BTAQ-${o['id'] ?? DateTime.now().millisecondsSinceEpoch}-${o['ticker'] ?? _ticker}-$_devId';
    showDialog(context: context, builder: (_) => AlertDialog(backgroundColor: _card, title: const Text('Bordereau Certifi\u00e9 \u03b2TAQ.AI', style: TextStyle(color: kGold, fontSize: 15, fontWeight: FontWeight.bold)), content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Donneur : $donneur', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)), Text('Terminal : $_devId', style: const TextStyle(color: _mut, fontSize: 11)), const Divider(color: Colors.white24), Text('${o['side'] ?? _side} ${o['qty'] ?? _qty.text} ${o['ticker'] ?? _ticker} @ ${fmtDt(o['price'] ?? _curPx)} $_sym', style: const TextStyle(color: Colors.white, fontSize: 12)), const SizedBox(height: 8), Center(child: CustomPaint(size: const Size(88, 88), painter: _QrPainter(sig)))]), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Fermer', style: TextStyle(color: kGold)))]));
  }
  Map<String, dynamic>? _slippageInfo() {
    final q = double.tryParse(_qty.text) ?? 0;
    if (q <= 0 || _lastPx <= 0) return null;
    final a1 = _asks.isNotEmpty ? (double.tryParse('${_asks.first['price']}') ?? 0) : 0.0;
    final aq1 = _asks.isNotEmpty ? (int.tryParse('${_asks.first['qty']}') ?? 0) : 0;
    final b1 = _bids.isNotEmpty ? (double.tryParse('${_bids.first['price']}') ?? 0) : 0.0;
    final bq1 = _bids.isNotEmpty ? (int.tryParse('${_bids.first['qty']}') ?? 0) : 0;
    final sp = (a1 > 0 && b1 > 0) ? (a1 - b1) : 0.0;
    final spPct = (_lastPx > 0 && sp > 0) ? (sp / _lastPx) * 100.0 : 0.0;
    final reasons = <String>[];
    double safePx = _curPx; int safeQty = q.round();
    if (_side == 'ACHAT') {
      final rA = a1 > 0 ? a1 : _lastPx;
      if (rA > 0 && (_isMkt || _curPx > rA + 0.0001)) {
        reasons.add(_isMkt ? 'Ordre au march\u00e9 : ex\u00e9cution non plafonn\u00e9e au-del\u00e0 du spread'
          : 'Prix (${_fmtPx(_curPx)} $_sym) > ${a1 > 0 ? "1re offre vente" : "cours r\u00e9f."} (${_fmtPx(rA)} $_sym)');
        safePx = rA;
      }
      if (aq1 > 0 && q > aq1) {
        reasons.add('Quantit\u00e9 (${q.round()}) > 1re limite carnet ($aq1 titres)');
        safeQty = aq1;
      }
    } else {
      final rB = b1 > 0 ? b1 : _lastPx;
      if (rB > 0 && (_isMkt || _curPx < rB - 0.0001)) {
        reasons.add(_isMkt ? 'Ordre au march\u00e9 : ex\u00e9cution non planch\u00e9e sous le spread'
          : 'Prix (${_fmtPx(_curPx)} $_sym) < ${b1 > 0 ? "1re demande achat" : "cours r\u00e9f."} (${_fmtPx(rB)} $_sym)');
        safePx = rB;
      }
      if (bq1 > 0 && q > bq1) {
        reasons.add('Quantit\u00e9 (${q.round()}) > 1re limite carnet ($bq1 titres)');
        safeQty = bq1;
      }
    }
    if (_utc10Qty > 0 && q > _utc10Qty) {
      reasons.add('Quantit\u00e9 (${q.round()}) > plafond liquidit\u00e9 UTC 10% ($_utc10Qty titres/s\u00e9ance sur VMQ $_avgVol20)');
      safeQty = safeQty > 0 ? min<int>(safeQty, _utc10Qty) : _utc10Qty;
    }
    if (spPct > 1.5) reasons.add('Spread carnet \u00e9largi (${spPct.toStringAsFixed(2)}% > 1.50%)');
    if ((_isStopOnly || _isStopLimit) && _lastPx > 0) {
      if (_stopVal <= 0) reasons.add('Seuil Stop requis (> 0 $_sym)');
      else if (_side == 'ACHAT' && _stopVal <= _lastPx) reasons.add('Stop Achat (${_fmtPx(_stopVal)} $_sym) <= cours (${_fmtPx(_lastPx)} $_sym)');
      else if (_side == 'VENTE' && _stopVal >= _lastPx) reasons.add('Stop Vente (${_fmtPx(_stopVal)} $_sym) >= cours (${_fmtPx(_lastPx)} $_sym)');
    }
    if (_isFok && ((_side == 'ACHAT' && aq1 > 0 && q > aq1) || (_side == 'VENTE' && bq1 > 0 && q > bq1))) reasons.add('Ordre FOK : qt\u00e9 > 1re limite carnet');
    if (reasons.isEmpty) return null;
    final refLim = _side == 'ACHAT' ? (a1 > 0 ? a1 : _lastPx) : (b1 > 0 ? b1 : _lastPx);
    final slipDt = (_isMkt ? sp : (_curPx - refLim).abs()) * q;
    return {'reasons': reasons, 'safePx': safePx, 'safeQty': safeQty, 'slipDt': slipDt, 'spPct': spPct};
  }
  Future<bool> _guardSlippage() async {
    final info = _slippageInfo();
    if (info == null) return true;
    final reasons = List<String>.from(info['reasons'] as List);
    final safePx = info['safePx'] as double; final safeQty = info['safeQty'] as int;
    final slipDt = info['slipDt'] as double;
    final res = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: _card,
      title: const Row(children: [Icon(Icons.warning_amber_rounded, color: Colors.amber, size: 22), SizedBox(width: 8),
        Expanded(child: Text('Protection Anti-Slippage', style: TextStyle(color: Colors.amber, fontSize: 15, fontWeight: FontWeight.bold)))]),
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        ...reasons.map((r) => Padding(padding: const EdgeInsets.only(bottom: 4),
          child: Text('\u2022 $r', style: const TextStyle(color: Colors.white, fontSize: 12)))),
        const Divider(color: Colors.white24, height: 14),
        Text('Impact slippage estim\u00e9 : ${_fmtPx(slipDt)} $_sym', style: const TextStyle(color: kGold, fontWeight: FontWeight.bold, fontSize: 12)),
        if (safePx > 0 || safeQty > 0) Padding(padding: const EdgeInsets.only(top: 6),
          child: Text('Tranche prudente (UTC 10%) : $safeQty $_ticker @ ${_dt3(safePx > 0 ? safePx : _lastPx)} $_sym \u2014 renouveler si le march\u00e9 reste stable',
            style: const TextStyle(color: Colors.cyanAccent, fontSize: 11.5))),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, 'CANCEL'), child: const Text('Annuler', style: TextStyle(color: Colors.white60))),
        TextButton(onPressed: () => Navigator.pop(ctx, 'FORCE'), child: const Text('Maintenir', style: TextStyle(color: Colors.orangeAccent))),
        ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: _bid, foregroundColor: Colors.white),
          onPressed: () => Navigator.pop(ctx, 'ADJUST'), child: const Text('Ajuster au carnet')),
      ],
    ));
    if (res == 'ADJUST') {
      setState(() {
        if (_isMkt) _modality = 'COURS LIMITE';
        if (safePx > 0) _px.text = safePx.toStringAsFixed(_dec);
        if (safeQty > 0) _qty.text = '$safeQty';
      });
      return false;
    }
    return res == 'FORCE';
  }
  Future<void> _openTicketScreen() async {
    if (!await _guardSlippage()) return;
    final q = (double.tryParse(_qty.text) ?? 1) <= 0 ? 1.0 : (double.tryParse(_qty.text) ?? 1);
    final ok = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => BrokerOrderTicketScreen(
      account: _acc, user: _me, ticker: _ticker, side: _side, modality: _modality, qty: q, price: _curPx, feeRate: _feeRate,
    )));
    if (ok == true) await _reload();
  }
  Future<void> _exec(bool simOnly) async {
    if (_ticker.isEmpty || _curPx <= 0) return;
    if (!simOnly && !await _guardSlippage()) return;
    setState(() => _busy = true);
    try { final body = {'account_id': _acc['id'] ?? 1, 'ticker': _ticker, 'side': _side, 'qty': double.tryParse(_qty.text) ?? 1, 'price': _curPx, 'modality': _modality, 'stop_price': _stopVal, 'exchange': _ex, 'currency': _sym, 'validity': _isFok ? 'FOK' : _validity, 'broker_email': _brokerMail.text}; if (simOnly) { final r = await (widget.isVirtual ? ApiClient.postAny('/virtual-portfolio/simuler-ordre', body) : ApiClient.simulerOrdre(body)); if (mounted) setState(() => _sim = r); return; } final res = await (widget.isVirtual ? ApiClient.postAny('/virtual-portfolio/passer-ordre', body) : ApiClient.passerOrdre(body)); await _reload(); if (mounted) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.statusCode < 300 ? 'Ordre $_side $_ticker ex\u00e9cut\u00e9' : '${jsonDecode(res.body)['detail'] ?? 'Erreur'}'))); if (res.statusCode < 300) _showTicket(body); } } finally { if (mounted) setState(() => _busy = false); }
  }
  List<double> get _tfPts { final src = _hist.isNotEmpty ? _hist : List.generate(20, (i) => (_lastPx > 0 ? _lastPx : 10.0) * (0.97 + i * 0.002)); final n = _tf == '15J' ? 15 : (_tf == '1M' ? 30 : (_tf == '3M' ? 90 : src.length)); return src.length > n ? src.sublist(src.length - n) : src; }
  String get _curr => const {'BVMT':'DT','TADAWUL':'SAR','JSE':'ZAR','EGX':'EGP','KWX':'KWD','ADX':'AED','CSE':'MAD','DFM':'AED','QSE':'QAR','BRVM':'FCFA','ASE':'JOD'}[_ex.toUpperCase()] ?? 'DT';
  @override
  Widget build(BuildContext context) {
    final list = _inst.where((e) => e['kind'] == _kind).toList(), ords = List<dynamic>.from(_acc['orders'] ?? []), pts = _tfPts;
    final curItem = list.where((e) => e['ticker'] == _ticker).toList();
    final curName = curItem.isNotEmpty ? '${curItem.first['name']}' : (_ticker.isEmpty ? 'Chargement...' : _ticker);
    final askSum = _asks.fold<double>(0, (s, e) => s + (double.tryParse('${e['qty']}') ?? 1));
    final bidSum = _bids.fold<double>(0, (s, e) => s + (double.tryParse('${e['qty']}') ?? 1));
    final bidRatio = (askSum + bidSum) > 0 ? bidSum / (askSum + bidSum) : 0.5;
    final mn = pts.reduce(min), mx = pts.reduce(max), estPx = _isMkt ? _lastPx : _curPx;
    final estTot = (double.tryParse(_qty.text) ?? 0) * estPx * (_side == 'ACHAT' ? (1 + _feeRate) : (1 - _feeRate));
    return Scaffold(backgroundColor: _bg,
      appBar: AppBar(backgroundColor: _bg, foregroundColor: Colors.white, titleSpacing: 4, title: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Row(children: [
        Text('Spot $_ex', style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)), const SizedBox(width: 6),
        ChoiceChip(visualDensity: VisualDensity.compact, materialTapTargetSize: MaterialTapTargetSize.shrinkWrap, label: const Text('Actions', style: TextStyle(fontSize: 10.5)), selected: _kind == 'ACTION',
          onSelected: (_) => setState(() { _kind = 'ACTION'; _syncPx(); })), const SizedBox(width: 4),
        ChoiceChip(visualDensity: VisualDensity.compact, materialTapTargetSize: MaterialTapTargetSize.shrinkWrap, label: Text('OPCVM (${_inst.where((e) => e['kind'] == 'OPCVM').length})', style: const TextStyle(fontSize: 10.5)),
          selected: _kind == 'OPCVM', onSelected: (_) => setState(() { _kind = 'OPCVM'; _syncPx(); }))])),
        actions: [
          IconButton(icon: const Icon(Icons.refresh, size: 20), onPressed: _busy ? null : _reload)]),
      body: ListView(padding: const EdgeInsets.all(10), children: [
        Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: const Color(0xFF102A43), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFF38BDF8).withOpacity(0.5))), child: Row(children: [const Icon(Icons.lock_outline, color: Color(0xFF38BDF8), size: 15), const SizedBox(width: 6), Expanded(child: Text(_acc.isEmpty ? 'Compte et lignes verrouill\u00e9s : $_ex ($_curr)' : 'Compte $_ex ($_curr) \u2022 ${_acc['account_name']} (${_acc['broker'] ?? ''})', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600))), const Text('ISOLEMENT ACTIF', style: TextStyle(color: Color(0xFF38BDF8), fontSize: 9.5, fontWeight: FontWeight.bold))])),
        InkWell(onTap: list.isEmpty ? null : () => _pickInst(list), child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(8), border: Border.all(color: kGold.withOpacity(0.45))),
          child: Row(children: [const Icon(Icons.search, color: kGold, size: 18), const SizedBox(width: 8),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_ticker.isEmpty ? 'Sélectionner une valeur' : '$_ticker \u2014 $curName',
                style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
              Text('Dernier cours : ${_dt3(_lastPx)} ${_proto['sym']}  \u2022  Marché Comptant $_ex (${_proto['settlement']})',
                style: const TextStyle(color: Colors.white70, fontSize: 10.5))])),
            const Icon(Icons.arrow_drop_down, color: Colors.white70), const SizedBox(width: 6),
            Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(color: (_varPct >= 0 ? _bid : _ask).withOpacity(0.18), borderRadius: BorderRadius.circular(5)),
              child: Text('${_varPct >= 0 ? '+' : ''}${_varPct.toStringAsFixed(2)}%',
                style: TextStyle(color: _varPct >= 0 ? _bid : _ask, fontWeight: FontWeight.bold, fontSize: 11.5)))]))),
        const SizedBox(height: 8), Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(flex: 57, child: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(10)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: ['ACHAT', 'VENTE'].map((s) => Expanded(child: GestureDetector(onTap: () => setState(() => _side = s),
              child: Container(padding: const EdgeInsets.symmetric(vertical: 8), decoration: BoxDecoration(color: _side == s ? (s == 'ACHAT' ? _bid : _ask) : _inp, borderRadius: BorderRadius.circular(6)),
                child: Center(child: Text(s == 'ACHAT' ? 'Acheter' : 'Vendre', style: TextStyle(color: _side == s ? Colors.white : Colors.white70, fontWeight: FontWeight.bold, fontSize: 13))))))).toList()),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(dropdownColor: const Color(0xFF0E1629), value: _modality,
              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
              decoration: InputDecoration(filled: true, fillColor: _inp, isDense: true, contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: kGold.withOpacity(0.35))),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: kGold))),
              items: _ordList.map((o) => DropdownMenuItem(value: o[0], child: Text(o[1]))).toList(),
              onChanged: (v) => setState(() { _modality = v ?? 'COURS LIMITE'; if (_stopPx.text.isEmpty && _lastPx > 0) _stopPx.text = _fmtPx(_lastPx); if (!_isMkt && _lastPx > 0) _px.text = _lastPx.toStringAsFixed(_dec); })),
            const SizedBox(height: 8),
            Container(width: double.infinity, margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6), decoration: BoxDecoration(color: const Color(0xFF0E1629), borderRadius: BorderRadius.circular(6), border: Border.all(color: kGold.withOpacity(0.35))), child: Text(_modRule(), style: const TextStyle(color: Colors.white70, fontSize: 10.5))),
          if (_isStopOnly || _isStopLimit) Padding(padding: const EdgeInsets.only(bottom: 8), child: TextField(controller: _stopPx, onChanged: (_) => setState(() {}), cursorColor: kGold, style: const TextStyle(color: Colors.amberAccent, fontSize: 14, fontWeight: FontWeight.bold), keyboardType: TextInputType.number, decoration: InputDecoration(filled: true, fillColor: _inp, contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11), labelText: 'Seuil d\u00e9clenchement Stop ($_sym)', labelStyle: const TextStyle(color: Colors.amberAccent, fontSize: 11.5, fontWeight: FontWeight.w600), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: Colors.amber)), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: kGold))))),
          if (!_isStopOnly) Row(children: [Expanded(child: TextField(controller: _px, enabled: !_isMkt, onChanged: (_) => setState(() {}),
              cursorColor: kGold, cursorWidth: 2.2,
              style: TextStyle(color: _isMkt ? Colors.white54 : Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
              keyboardType: TextInputType.number,
              decoration: InputDecoration(filled: true, fillColor: _isMkt ? _inp : const Color(0xFF1B2E4B),
                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                labelText: _isMkt ? 'Prix au march\u00e9 (ATP)' : (_modality == 'SEUIL DECLENCHEMENT' ? 'Seuil ($_sym)' : 'Prix limite ($_sym)'),
                labelStyle: const TextStyle(color: kGold, fontSize: 11.5, fontWeight: FontWeight.w600),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: kGold.withOpacity(0.45))),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: kGold, width: 1.8)),
                disabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: Colors.white12))))),
              if (!_isMkt) ...[const SizedBox(width: 4), InkWell(onTap: () => _stepPx(-1), child: Container(padding: const EdgeInsets.all(11), decoration: BoxDecoration(color: const Color(0xFF1B2E4B), borderRadius: BorderRadius.circular(6), border: Border.all(color: kGold.withOpacity(0.35))), child: const Icon(Icons.remove, color: kGold, size: 16))),
                const SizedBox(width: 4), InkWell(onTap: () => _stepPx(1), child: Container(padding: const EdgeInsets.all(11), decoration: BoxDecoration(color: const Color(0xFF1B2E4B), borderRadius: BorderRadius.circular(6), border: Border.all(color: kGold.withOpacity(0.35))), child: const Icon(Icons.add, color: kGold, size: 16)))]]),
            const SizedBox(height: 10),
            TextField(controller: _qty, onChanged: (_) => setState(() {}),
              cursorColor: kGold, cursorWidth: 2.2,
              style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
              keyboardType: TextInputType.number,
              decoration: InputDecoration(filled: true, fillColor: const Color(0xFF1B2E4B),
                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                labelText: 'Quantit\u00e9 ($_ticker)',
                labelStyle: const TextStyle(color: kGold, fontSize: 11.5, fontWeight: FontWeight.w600),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: kGold.withOpacity(0.45))),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: kGold, width: 1.8)))),
            Slider(value: _pct, activeColor: _side == 'ACHAT' ? _bid : _ask, inactiveColor: _inp, divisions: 4, label: '${(_pct * 100).round()}%', onChanged: _applyPct),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(_hasAcc ? 'Dispo ($_ex)' : 'Compte $_ex non ouvert', style: TextStyle(color: Colors.white70, fontSize: 11)), Text('${_dt3(_cash)} $_sym', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600))]),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(_side == 'ACHAT' ? 'Achat max.' : 'Détenu (Vente max.)', style: const TextStyle(color: Colors.white70, fontSize: 11)), Text('$_maxQty $_ticker', style: TextStyle(color: (double.tryParse(_qty.text) ?? 0) > _maxQty ? _ask : Colors.white, fontSize: 11, fontWeight: FontWeight.w600))]),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(_side == 'ACHAT' ? 'Total est. (TTC)' : 'Net vente est. (TTC)', style: const TextStyle(color: Colors.white70, fontSize: 11)), Text('${_dt3(estTot)} $_sym', style: const TextStyle(color: kGold, fontSize: 11, fontWeight: FontWeight.bold))]),
            if (_slippageInfo() != null) Container(
              margin: const EdgeInsets.only(top: 6),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(color: Colors.amber.withOpacity(0.14), borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.amber.withOpacity(0.55))),
              child: Row(children: [const Icon(Icons.shield_outlined, color: Colors.amber, size: 15), const SizedBox(width: 6),
                Expanded(child: Text((_slippageInfo()!['reasons'] as List).first.toString(),
                  style: const TextStyle(color: Colors.amber, fontSize: 10, fontWeight: FontWeight.w600)))])),
            const SizedBox(height: 8),
            SizedBox(width: double.infinity, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: _side == 'ACHAT' ? _bid : _ask, disabledBackgroundColor: Colors.white12, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 11)),
              onPressed: (_busy || !_hasAcc || (double.tryParse(_qty.text) ?? 0) <= 0 || (double.tryParse(_qty.text) ?? 0) > _maxQty) ? null : _openTicketScreen,
              child: Text(!_hasAcc ? 'Ouvrir un compte $_ex pour n?gocier' : (double.tryParse(_qty.text) ?? 0) > _maxQty ? (_side == 'ACHAT' ? 'Solde insuffisant' : 'Position insuffisante') : '${_side == 'ACHAT' ? 'Acheter' : 'Vendre'} $_ticker', style: const TextStyle(fontWeight: FontWeight.bold)))),
            Row(children: [Expanded(child: TextButton(onPressed: () => _exec(true), child: const Text('Exécution virtuelle', style: TextStyle(color: kGold, fontSize: 10.5)))), Expanded(child: TextButton(onPressed: _openTicketScreen, child: const Text('Courtier & Ticket', style: TextStyle(color: Colors.cyanAccent, fontSize: 10.5))))]),
            if (_sim != null) Text('UTC 25%: ${_dt3(_sim!["max_utc_25"] ?? 0)} | Slip: ${_dt3(_sim!["max_slippage_1st"] ?? 0)} $_sym', style: const TextStyle(color: kGold, fontSize: 10)),
          ]))),
          const SizedBox(width: 8),
          Expanded(flex: 43, child: Container(padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(10)),
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Carnet $_ex', style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold)),
                Container(padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(color: (_bookMode == 'LIVE' ? _bid : (_bookMode == 'LAST_SESSION' ? Colors.cyanAccent : Colors.amber)).withOpacity(0.18), borderRadius: BorderRadius.circular(4)),
                  child: Text(_bookMode == 'LIVE' ? 'LIVE BVMT' : ((_bookMode == 'LAST_SESSION' || _bookMode == 'BOOK_5L') ? 'CARNET 5L' : 'CARNET VIDE'),
                    style: TextStyle(color: _bookMode == 'LIVE' ? _bid : (_bookMode == 'LAST_SESSION' ? Colors.cyanAccent : Colors.amber), fontSize: 8, fontWeight: FontWeight.bold)))]),
              if (_bookTime.isNotEmpty) Align(alignment: Alignment.centerRight,
                child: Text('Optiq $_bookTime', style: const TextStyle(color: Colors.white38, fontSize: 8.5))),
              const SizedBox(height: 3),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Prix ($_sym)', style: TextStyle(color: _mut, fontSize: 9.5)),
                Text('Qt\u00e9 (Ord)', style: TextStyle(color: _mut, fontSize: 9.5))]),
              const SizedBox(height: 3),
              if (_asks.isEmpty) const Padding(padding: EdgeInsets.symmetric(vertical: 4),
                child: Text('Aucune offre vente', style: TextStyle(color: Colors.white38, fontSize: 10))),
              ..._asks.map((a) { final ok = double.tryParse('${a['price']}') != null;
                return InkWell(onTap: !ok ? null : () => setState(() { if (!_isMkt) _px.text = '${a['price']}'; }),
                  child: Padding(padding: const EdgeInsets.symmetric(vertical: 2.5),
                    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text('${a['price']}', style: TextStyle(color: ok ? _ask : Colors.white54, fontSize: 10.5, fontFamily: 'monospace')),
                      Text((a['ord'] ?? 0) > 0 ? '${a['qty']} (${a['ord']})' : '${a['qty']}', style: const TextStyle(color: Colors.white70, fontSize: 10.5))]))); }),
              Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Column(children: [
                Text(_lastPx.toStringAsFixed(_dec), style: TextStyle(color: _varPct >= 0 ? _bid : _ask, fontSize: 15, fontWeight: FontWeight.bold)),
                Text('Cours ref. $_sym', style: TextStyle(color: Colors.white54, fontSize: 9.5))])),
              if (_bids.isEmpty) const Padding(padding: EdgeInsets.symmetric(vertical: 4),
                child: Text('Aucune demande achat', style: TextStyle(color: Colors.white38, fontSize: 10))),
              ..._bids.map((b) { final ok = double.tryParse('${b['price']}') != null;
                return InkWell(onTap: !ok ? null : () => setState(() { if (!_isMkt) _px.text = '${b['price']}'; }),
                  child: Padding(padding: const EdgeInsets.symmetric(vertical: 2.5),
                    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text('${b['price']}', style: TextStyle(color: ok ? _bid : Colors.white54, fontSize: 10.5, fontFamily: 'monospace')),
                      Text((b['ord'] ?? 0) > 0 ? '${b['qty']} (${b['ord']})' : '${b['qty']}', style: const TextStyle(color: Colors.white70, fontSize: 10.5))]))); }),
              const SizedBox(height: 6),
              Row(children: [Text('${(bidRatio * 100).toStringAsFixed(0)}%', style: const TextStyle(color: _bid, fontSize: 9.5)),
                Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: LinearProgressIndicator(value: bidRatio, backgroundColor: _ask, color: _bid, minHeight: 4))),
                Text('${((1 - bidRatio) * 100).toStringAsFixed(0)}%', style: const TextStyle(color: _ask, fontSize: 9.5))]),
              if (_sMin > 0 && _sMax > 0) Padding(padding: const EdgeInsets.only(top: 5),
                child: Text('Seuils: ${_sMin.toStringAsFixed(_dec)} - ${_sMax.toStringAsFixed(_dec)}', style: const TextStyle(color: Colors.white38, fontSize: 8.5))),
            ]))),
        ]),
        const SizedBox(height: 8),
        Container(padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(10)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Row(children: ['15J', '1M', '3M', '1A'].map((t) => Padding(padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(onTap: () => setState(() => _tf = t),
                  child: Text(t, style: TextStyle(color: _tf == t ? kGold : Colors.white60, fontWeight: FontWeight.bold, fontSize: 11))))).toList()),
              Wrap(spacing: 6, children: [
                const Text('\u25cf Cours', style: TextStyle(color: Color(0xFFE040FB), fontSize: 9.5)),
                GestureDetector(onTap: () => setState(() => _showMm20 = !_showMm20),
                  child: Text('\u25cf MM20', style: TextStyle(color: _showMm20 ? Colors.cyanAccent : Colors.white24, fontSize: 9.5, fontWeight: FontWeight.bold))),
                GestureDetector(onTap: () => setState(() => _showMm50 = !_showMm50),
                  child: Text('\u25cf MM50', style: TextStyle(color: _showMm50 ? Colors.orangeAccent : Colors.white24, fontSize: 9.5, fontWeight: FontWeight.bold))),
                GestureDetector(onTap: () => setState(() => _showBb = !_showBb),
                  child: Text('\u25a0 BB(20,2)', style: TextStyle(color: _showBb ? kGold : Colors.white24, fontSize: 9.5, fontWeight: FontWeight.bold))),
              ])
            ]),
            const SizedBox(height: 4),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Min: ${mn.toStringAsFixed(_dec)} $_sym', style: const TextStyle(color: Colors.white70, fontSize: 10)),
              Text('Med: ${((mn + mx) / 2).toStringAsFixed(_dec)} $_sym', style: const TextStyle(color: Colors.white54, fontSize: 9.5)),
              Text('Max: ${mx.toStringAsFixed(_dec)} $_sym', style: const TextStyle(color: Colors.white70, fontSize: 10))]),
            const SizedBox(height: 6),
            SizedBox(height: 150, width: double.infinity,
              child: CustomPaint(painter: _SpotChartPainter(_hist.isNotEmpty ? _hist : pts, pts.length, _showMm20, _showMm50, _showBb))),
          ])),
        const SizedBox(height: 8),
        Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(10)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(widget.isVirtual
            ? 'Derniers ordres simul\u00e9s (${ords.length > 3 ? "3 / ${ords.length}" : ords.length})'
            : 'Derniers ordres (${ords.length > 3 ? "3 / ${ords.length}" : ords.length}) \u2022 Toucher pour Ticket QR',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
          ...ords.take(3).map((o) => InkWell(onTap: () => _showTicket(Map<String, dynamic>.from(o)),
            child: Padding(padding: const EdgeInsets.only(top: 5),
              child: Text('${o['side']} ${o['qty']} ${o['ticker']} @ ${_dt3(double.tryParse('${o['price']}') ?? 0)} $_sym \u2022 ${o['status'] ?? ''}',
                style: const TextStyle(color: Colors.white70, fontSize: 11))))),
          if (!widget.isVirtual) Padding(padding: const EdgeInsets.only(top: 8), child: InkWell(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BrokerOrdersScreen())), child: const Row(children: [Icon(Icons.list_alt, color: kGold, size: 15), SizedBox(width: 6), Flexible(child: Text('Suivi complet des ordres courtier (En cours / Ex\u00e9cut\u00e9s / Annul\u00e9s) \u2192', style: TextStyle(color: kGold, fontWeight: FontWeight.bold, fontSize: 11.5)))]))), 
        ])) ]),
    );
  }
}
class _SpotChartPainter extends CustomPainter {
  final List<double> full; final int win; final bool showMm20, showMm50, showBb;
  _SpotChartPainter(this.full, this.win, this.showMm20, this.showMm50, this.showBb);
  @override void paint(Canvas c, Size s) {
    if (full.length < 2) return;
    final start = max<int>(0, full.length - max<int>(2, win)), n = full.length - start;
    final mm20 = <double>[], mm50 = <double>[], bbUp = <double>[], bbLo = <double>[];
    for (int idx = start; idx < full.length; idx++) {
      final w20 = full.sublist(max<int>(0, idx - 19), idx + 1);
      final m20 = w20.reduce((a, b) => a + b) / w20.length;
      final v20 = w20.map((x) => (x - m20) * (x - m20)).reduce((a, b) => a + b) / w20.length;
      final sd = sqrt(v20);
      mm20.add(m20); bbUp.add(m20 + 2 * sd); bbLo.add(m20 - 2 * sd);
      final w50 = full.sublist(max<int>(0, idx - 49), idx + 1);
      mm50.add(w50.reduce((a, b) => a + b) / w50.length);
    }
    final pts = full.sublist(start);
    final all = <double>[...pts, if (showMm20) ...mm20, if (showMm50) ...mm50, if (showBb) ...bbUp, if (showBb) ...bbLo];
    final mn = all.reduce(min), mx = all.reduce(max), span = (mx - mn) == 0 ? 1.0 : (mx - mn);
    const padY = 12.0; final h = s.height - padY * 2;
    Offset pt(int i, double v) => Offset(i * s.width / (n - 1), padY + h - ((v - mn) / span) * h);
    final pGrid = Paint()..color = Colors.white10..strokeWidth = 0.8;
    for (final y in [padY, padY + h / 2, padY + h]) { c.drawLine(Offset(0, y), Offset(s.width, y), pGrid); }
    if (showBb && n > 1) {
      final band = Path()..moveTo(0, pt(0, bbUp[0]).dy);
      for (int i = 1; i < n; i++) { band.lineTo(pt(i, bbUp[i]).dx, pt(i, bbUp[i]).dy); }
      for (int i = n - 1; i >= 0; i--) { band.lineTo(pt(i, bbLo[i]).dx, pt(i, bbLo[i]).dy); }
      band.close();
      c.drawPath(band, Paint()..color = const Color(0xFFFFD4AF37).withOpacity(0.10)..style = PaintingStyle.fill);
      final pBb = Paint()..color = const Color(0xFFFFD4AF37).withOpacity(0.55)..strokeWidth = 1.0..style = PaintingStyle.stroke;
      final uP = Path()..moveTo(0, pt(0, bbUp[0]).dy), lP = Path()..moveTo(0, pt(0, bbLo[0]).dy);
      for (int i = 1; i < n; i++) { uP.lineTo(pt(i, bbUp[i]).dx, pt(i, bbUp[i]).dy); lP.lineTo(pt(i, bbLo[i]).dx, pt(i, bbLo[i]).dy); }
      c.drawPath(uP, pBb); c.drawPath(lP, pBb);
    }
    void drawCurve(List<double> arr, Color col, double w) {
      final path = Path()..moveTo(0, pt(0, arr[0]).dy);
      for (int i = 1; i < n; i++) { path.lineTo(pt(i, arr[i]).dx, pt(i, arr[i]).dy); }
      c.drawPath(path, Paint()..color = col..strokeWidth = w..style = PaintingStyle.stroke);
    }
    if (showMm50) drawCurve(mm50, Colors.orangeAccent, 1.3);
    if (showMm20) drawCurve(mm20, Colors.cyanAccent, 1.4);
    drawCurve(pts, const Color(0xFFE040FB), 2.0);
  }
  @override bool shouldRepaint(covariant CustomPainter old) => true;
}

class _QrPainter extends CustomPainter {
  final String seed;
  _QrPainter(this.seed);
  @override void paint(Canvas c, Size s) { final p = Paint()..color = Colors.white; c.drawRect(Offset.zero & s, p); final b = Paint()..color = Colors.black; final cell = s.width / 11; var h = seed.codeUnits.fold(7, (a, e) => (a * 31 + e) & 0x7fffffff); for (int r = 0; r < 11; r++) { for (int col = 0; col < 11; col++) { h = (h * 1103515245 + 12345) & 0x7fffffff; if ((r < 3 && col < 3) || (r < 3 && col > 7) || (r > 7 && col < 3) || (h % 3 == 0)) c.drawRect(Rect.fromLTWH(col * cell, r * cell, cell, cell), b); } } }
  @override bool shouldRepaint(covariant CustomPainter old) => false;
}


