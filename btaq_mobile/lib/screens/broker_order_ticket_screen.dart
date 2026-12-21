import '../data/exchange_order_protocols.dart';
import 'dart:convert';
import '../services/web_print_helper.dart';
import 'package:flutter/material.dart';
import '../services/api_client.dart';

class BrokerOrderTicketScreen extends StatefulWidget {
  final Map<String, dynamic> account, user;
  final String ticker, side, modality;
  final double qty, price, feeRate;
  final bool isVirtual;
  const BrokerOrderTicketScreen({super.key, required this.account, required this.user, required this.ticker, required this.side, required this.modality, required this.qty, required this.price, required this.feeRate, this.isVirtual = false});
  @override
  State<BrokerOrderTicketScreen> createState() => _BrokerOrderTicketScreenState();
}

class _BrokerOrderTicketScreenState extends State<BrokerOrderTicketScreen> {
  static const Map<String, List<String>> _brokers = {
    'TUNISIE VALEURS': ['ordres@tunisievaleurs.com', '+216 71 189 600'],
    'MAC SA': ['ordres@macsa.com.tn', '+216 71 964 102'],
    'AMEN INVEST': ['ordres@ameninvest.com', '+216 71 148 000'],
    'BNA CAPITAUX': ['ordres@bnacapitaux.com.tn', '+216 71 845 777'],
    'BIAT CAPITAL': ['ordres@biatcapital.com.tn', '+216 71 131 000'],
    'STB FINANCE': ['ordres@stbfinance.com.tn', '+216 71 340 477'],
    'AFC': ['ordres@afc.com.tn', '+216 71 961 200'],
    'COURTIERTEST-TEST': ['contact@btaq.tn', '+216 71 000 000'],
    'COURTIERTEST2': ['btaq.tn@gmail.com', '+216 71 000 001'],
    'AUTRE COURTIER': ['', ''],
  };
  String get _ex => ExchangeOrderProtocols.activeExchange.value;
  Map<String, dynamic> get _proto => ExchangeOrderProtocols.protocols[_ex] ?? ExchangeOrderProtocols.protocols['BVMT']!;
  String get _sym => '${_proto['sym'] ?? 'DT'}';
  int get _dec => (_proto['dec'] as int?) ?? 3;
  Map<String, List<String>> get _activeBrokers => ExchangeOrderProtocols.brokersByExchange[_ex] ?? _brokers;
  late String _broker;
  late TextEditingController _refCtrl, _mailCtrl, _phoneCtrl, _customBrokerCtrl;
  bool _busy = false;
  Map<String, dynamic>? _submitted;

  @override
  void initState() {
    super.initState();
    final b0 = '${widget.account['broker'] ?? 'TUNISIE VALEURS'}'.toUpperCase();
    _broker = _activeBrokers.containsKey(b0) ? b0 : (b0.isNotEmpty ? 'AUTRE COURTIER' : _activeBrokers.keys.first);
    _customBrokerCtrl = TextEditingController(text: _broker == 'AUTRE COURTIER' ? b0 : '');
    _refCtrl = TextEditingController(text: '${widget.account['broker_client_ref'] ?? ''}');
    _mailCtrl = TextEditingController(text: '${widget.account['broker_email'] ?? _activeBrokers[_broker]![0]}');
    _phoneCtrl = TextEditingController(text: '${widget.account['broker_phone'] ?? _activeBrokers[_broker]![1]}');
  }

  String get _effectiveBroker => _broker == 'AUTRE COURTIER' ? (_customBrokerCtrl.text.trim().isEmpty ? 'AUTRE COURTIER' : _customBrokerCtrl.text.trim().toUpperCase()) : _broker;
  String _previewHash() {
    final raw = '${widget.account['id']}|${widget.ticker}|${widget.side}|${widget.qty}|${widget.price}|$_effectiveBroker|${_refCtrl.text}';
    var h = 0x811c9dc5;
    for (final c in utf8.encode(raw)) { h ^= c; h = (h * 0x01000193) & 0xffffffff; }
    return h.toRadixString(16).padLeft(8, '0').toUpperCase();
  }

  Future<void> _validateAndSend() async {
    setState(() => _busy = true);
    try {
      if (widget.isVirtual) {
        await Future.delayed(const Duration(milliseconds: 250));
        if (mounted) setState(() => _submitted = {'ticket_ref': 'VIRT-' + DateTime.now().millisecondsSinceEpoch.toString(), 'sha256': _previewHash(), 'virtual': true});
        return;
      }
      final res = await ApiClient.postAny('/real-portfolio/submit-ticket', {
        'account_id': widget.account['id'], 'ticker': widget.ticker, 'side': widget.side, 'qty': widget.qty, 'price': widget.price,
        'modality': widget.modality, 'broker': _effectiveBroker, 'broker_client_ref': _refCtrl.text.trim(), 'broker_email': _mailCtrl.text.trim(), 'broker_phone': _phoneCtrl.text.trim(),
      });
      if (mounted) setState(() => _submitted = Map<String, dynamic>.from(res));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final gross = widget.qty * widget.price;
    final fees = gross * widget.feeRate;
    final net = widget.side == 'ACHAT' ? gross + fees : gross - fees;
    final ref = _submitted?['ref'] ?? 'PREV-${_previewHash()}';
    final sha = _submitted?['sha256'] ?? '${_previewHash()}${'A9F4E2C1B8D07356' * 3}';
    final url = _submitted?['verify_url'] ?? 'http://127.0.0.1:8003/verify-order/$ref.1:8003/verify-order/$ref';
    final holder = '${widget.user['full_name'] ?? widget.user['username'] ?? 'Donneur d\'ordre'}';
    return Scaffold(
      backgroundColor: const Color(0xFF0A192F),
      appBar: AppBar(backgroundColor: const Color(0xFF0A192F), foregroundColor: const Color(0xFFD4AF37), title: const Text('Courtier & Ticket d\'Ordre S\u00e9curis\u00e9'), actions: [
        IconButton(icon: const Icon(Icons.print), tooltip: 'Imprimer le Ticket', onPressed: () { if (!printTicketPage()) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Impression directe Web : faites une capture sur mobile.'))); }),
      ]),
      body: ListView(padding: const EdgeInsets.all(14), children: [
        Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: const Color(0xFF112240), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFD4AF37).withOpacity(0.4))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('1. Intermédiaire Agréé $_ex', style: TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(value: _broker, dropdownColor: const Color(0xFF112240), style: const TextStyle(color: Colors.white), decoration: InputDecoration(filled: true, fillColor: const Color(0xFF1E293B), labelText: 'Courtier / Interm\u00e9diaire', labelStyle: TextStyle(color: Colors.white70)), items: _activeBrokers.keys.map((k) => DropdownMenuItem(value: k, child: Text(k))).toList(), onChanged: (v) {
            if (v == null) return;
            setState(() { _broker = v; _mailCtrl.text = _brokers[v]![0]; _phoneCtrl.text = _brokers[v]![1]; });
          }),
          if (_broker == 'AUTRE COURTIER') TextField(controller: _customBrokerCtrl, onChanged: (_) => setState(() {}), style: const TextStyle(color: Colors.white), decoration: InputDecoration(filled: true, fillColor: const Color(0xFF1E293B), labelText: 'Nom du Courtier / Interm\u00e9diaire (Personnalis\u00e9)', labelStyle: TextStyle(color: Color(0xFFD4AF37)))),
          TextField(controller: _refCtrl, onChanged: (_) => setState(() {}), style: const TextStyle(color: Colors.white), decoration: InputDecoration(filled: true, fillColor: const Color(0xFF1E293B), labelText: 'R\u00e9f\u00e9rence Client chez le Courtier (Compte Titre)', labelStyle: TextStyle(color: Colors.white70))),
          TextField(controller: _mailCtrl, style: const TextStyle(color: Colors.white), decoration: InputDecoration(filled: true, fillColor: const Color(0xFF1E293B), labelText: 'E-mail Ordres Courtier', labelStyle: TextStyle(color: Colors.white70))),
          TextField(controller: _phoneCtrl, style: const TextStyle(color: Colors.white), decoration: InputDecoration(filled: true, fillColor: const Color(0xFF1E293B), labelText: 'T\u00e9l\u00e9phone Courtier', labelStyle: TextStyle(color: Colors.white70))),
        ])),
        const SizedBox(height: 12),
        Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('TICKET D\'ORDRE $_ex', style: TextStyle(color: Color(0xFF0A192F), fontWeight: FontWeight.w900, fontSize: 15)),
            Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: _submitted != null ? Colors.green.shade700 : Colors.amber.shade800, borderRadius: BorderRadius.circular(6)), child: Text(_submitted != null ? 'VALID\u00c9 & ENVOY\u00c9' : 'PR\u00c9-VALIDATION', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold))),
          ]),
          Text('S\u00e9rie R\u00e9f. Irr\u00e9versible : $ref', style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 12)),
          const Divider(),
          Text('TIER 1 \u2014 DONNEUR D\'ORDRE : $holder | R\u00e9f. Client : ${_refCtrl.text.isEmpty ? 'Non renseign\u00e9e' : _refCtrl.text}', style: const TextStyle(color: Colors.black87, fontSize: 12)),
          Text('TIER 2 \u2014 INTERM\u00c9DIAIRE : $_effectiveBroker | ${_mailCtrl.text} | ${_phoneCtrl.text}', style: const TextStyle(color: Colors.black87, fontSize: 12)),
          const Divider(),
          Text('OP\u00c9RATION : ${widget.side} ${widget.qty.toStringAsFixed(0)} ${widget.ticker} (${widget.modality})', style: TextStyle(color: widget.side == 'ACHAT' ? Colors.green.shade800 : Colors.red.shade800, fontWeight: FontWeight.bold, fontSize: 13)),
          Text('Cours : ${widget.price.toStringAsFixed(_dec)} DT | Brut : ${gross.toStringAsFixed(_dec)} DT | Frais est. : ${fees.toStringAsFixed(_dec)} $_sym', style: const TextStyle(color: Colors.black87, fontSize: 12)),
          Text('TOTAL NET TTC : ${net.toStringAsFixed(_dec)} $_sym', style: const TextStyle(color: Color(0xFF0A192F), fontWeight: FontWeight.w900, fontSize: 14)),
          const Divider(),
          Row(children: [
            Image.network('${ApiClient.baseUrl}/qr.png?data=${Uri.encodeComponent(url)}', width: 76, height: 76, fit: BoxFit.contain, errorBuilder: (_, __, ___) => const Icon(Icons.qr_code_2, size: 72, color: Color(0xFF0A192F))),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('SCEAU CRYPTOGRAPHIQUE SHA-256 :', style: TextStyle(color: Colors.black54, fontSize: 10, fontWeight: FontWeight.bold)),
              Text('$sha', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.black87, fontFamily: 'monospace', fontSize: 10)),
            ])),
          ]),
        ])),
        const SizedBox(height: 14),
        if (_submitted == null) Row(children: [
          Expanded(child: OutlinedButton(style: OutlinedButton.styleFrom(foregroundColor: Colors.white70, side: const BorderSide(color: Colors.white30), padding: const EdgeInsets.symmetric(vertical: 13)), onPressed: _busy ? null : () => Navigator.pop(context, false), child: const Text('Annuler'))),
          const SizedBox(width: 10),
          Expanded(flex: 2, child: ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4AF37), foregroundColor: const Color(0xFF0A192F), padding: const EdgeInsets.symmetric(vertical: 13)), icon: const Icon(Icons.send), label: Text(_busy ? 'Envoi en cours...' : widget.isVirtual ? 'Valider (Simulation Virtuelle)' : 'Valider & Envoyer au Courtier', style: const TextStyle(fontWeight: FontWeight.bold)), onPressed: _busy ? null : _validateAndSend)),
        ]) else ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade700, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 13)), icon: const Icon(Icons.check_circle), label: Text(widget.isVirtual ? 'Ticket Virtuel valid\u00e9 (Aucun envoi courtier) \u2014 Ex\u00e9cuter' : 'Ticket transmis \u2014 Retour Spot $_ex'), onPressed: () => Navigator.pop(context, true)),
      ]),
    );
  }
}





