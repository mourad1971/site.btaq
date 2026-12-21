import 'package:flutter/services.dart';
import '../services/btaq_ai_responder.dart';
import '../widgets/pro_widgets.dart';
import 'dart:async';
import 'orders_screen.dart';
import 'package:flutter/material.dart';
import '../services/api_client.dart';

class ForumTradersScreen extends StatefulWidget {
  const ForumTradersScreen({super.key});
  @override State<ForumTradersScreen> createState() => _ForumTradersScreenState();
}

class _ForumTradersScreenState extends State<ForumTradersScreen> {
  final _subj = TextEditingController(), _msg = TextEditingController();
  String _topic = 'March\u00e9 Spot', _user = '';
  List<dynamic> _posts = []; bool _ld = true;
  @override void initState() { super.initState(); _init(); }
  @override void dispose() { _subj.dispose(); _msg.dispose(); super.dispose(); }
  Future<void> _init() async { try { final me = await ApiClient.getAuthMe(); _user = (me['full_name'] ?? me['username'] ?? '').toString(); } catch (_) {} await _load(); }
  Future<void> _load() async { try { final r = await ApiClient.getForumPosts(limit: 30); if (mounted) setState(() { _posts = (r['posts'] as List?) ?? []; _ld = false; }); } catch (_) { if (mounted) setState(() => _ld = false); } }
  Future<void> _send() async { if (_user.isEmpty || _msg.text.trim().isEmpty) return; final m = _msg.text.trim(); final tp = _subj.text.trim().isEmpty ? _topic : '$_topic \u2022 ${_subj.text.trim()}'; _subj.clear(); _msg.clear(); try { await ApiClient.createForumPost({'author': _user, 'topic': tp, 'message': m}); } catch (_) {} final ai = await BtaqAiResponder.reply(category: _topic, question: '$tp : $m', isForum: true); if (mounted) setState(() { _posts.insert(0, {'author': _user, 'topic': tp, 'message': m, 'ai_reply': ai, 'created_at': 'À l\'instant'}); }); }
  @override Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(backgroundColor: const Color(0xFF0A192F), foregroundColor: const Color(0xFFD4AF37), title: const Text('Forum Traders (Membres)')), body: _ld ? const Center(child: CircularProgressIndicator()) : Column(children: [
      if (_user.isEmpty) Container(width: double.infinity, color: Colors.amber.shade100, padding: const EdgeInsets.all(12), child: const Text('\u{1F512} R\u00e9serv\u00e9 aux membres inscrits. Connectez-vous pour lire et publier sur le Forum Traders.', style: TextStyle(fontWeight: FontWeight.bold)))
      else Padding(padding: const EdgeInsets.all(12), child: Column(children: [DropdownButtonFormField<String>(isExpanded: true, value: _topic, decoration: const InputDecoration(labelText: 'Th\u00e8me', prefixIcon: Icon(Icons.category_outlined), border: OutlineInputBorder()), items: ['March\u00e9 Spot', 'Fiscalit\u00e9 & CEA', 'Analyse Technique & IA', 'OPCVM & Placement', 'Macro\u00e9conomie & Devises', 'Questions D\u00e9butants'].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(), onChanged: (v) { if (v != null) setState(() => _topic = v); }), const SizedBox(height: 8), TextField(controller: _subj, decoration: const InputDecoration(labelText: 'Sujet / Titre de discussion', hintText: 'Ex: Perspectives BIAT ou Plafond CEA...', prefixIcon: Icon(Icons.title), border: OutlineInputBorder())), const SizedBox(height: 8), Row(children: [Expanded(child: TextField(controller: _msg, decoration: const InputDecoration(labelText: 'Message', hintText: 'Votre analyse de march\u00e9...', border: OutlineInputBorder()))), const SizedBox(width: 8), ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0A192F), foregroundColor: const Color(0xFFD4AF37)), onPressed: _send, child: const Text('Publier'))])])),
        if (_user.isNotEmpty)
          Expanded(
            child: ListView.builder(
              itemCount: _posts.length,
              itemBuilder: (_, i) {
                final p = _posts[i];
                final ai = (p['ai_reply'] ?? '').toString();
                return Card(color: Colors.white, margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5), child: ListTile(
                  title: Text('${p['topic']} \u2022 ${p['author']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${(p['message'] ?? '').toString().replaceAll('&#x27;', '\'')}\n${p['created_at'] ?? ''}'),
                    if (ai.isNotEmpty) Container(margin: const EdgeInsets.only(top: 8), padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: const Color(0xFF0A192F), borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFD4AF37))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(ai, textDirection: RegExp(r'[\u0600-\u06FF]').hasMatch(ai) ? TextDirection.rtl : TextDirection.ltr, style: const TextStyle(color: Colors.white, fontSize: 12, height: 1.35)),
                      const SizedBox(height: 8),
                      BottomForumRequestBar.actionRow(context, '${p['topic'] ?? ''}'),
                    ])),
                  ]),
                ));
              },
            ),
          ),
    ]));
  }
}

class AppGuideScreen extends StatefulWidget {
  const AppGuideScreen({super.key});
  @override
  State<AppGuideScreen> createState() => _AppGuideScreenState();
}

class _AppGuideScreenState extends State<AppGuideScreen> {
  String _q = '';
  static const _chapters = [
    ['1. Vitrine Globale Multi-March\u00e9s', '1. Global Multi-Market Hub', 'Consultez en temps r\u00e9el BVMT (Tunisie), Tadawul (Arabie saoudite), ADX (Abou Dabi) et DFM (Duba\u00ef), convertissez les indices en TND/USD/SAR/AED et basculez FR/EN.', 'Monitor BVMT (Tunisia), Tadawul (Saudi Arabia), ADX (Abu Dhabi) and DFM (Dubai), convert indices into TND/USD/SAR/AED and switch FR/EN anytime.'],
    ['2. Agent IA Financier & Portefeuilles \u00c9quilibr\u00e9s', '2. AI Financial Agent & Balanced Portfolios', 'L\u2019Agent IA analyse votre budget et votre profil de risque pour proposer des portefeuilles \u00e9quilibr\u00e9s (Conservateur, Mod\u00e9r\u00e9, Dynamique) sous plafonds prudentiels (10 % UCITS) et liquidit\u00e9.', 'The AI Agent analyzes your budget and risk profile to build balanced portfolios (Conservative, Moderate, Dynamic) under prudential caps (10% UCITS) and liquidity filters.'],
    ['3. \u00c9tude Pr\u00e9visionnelle IA & Golden Cross', '3. AI Forecasting Study & Golden Cross', 'Visualisez le c\u00f4ne probabiliste Monte Carlo (IC 68 % / 95 %), calculez le cours d\u2019ouverture ex-dividende net (RAS 10 %) et d\u00e9tectez les signaux Golden/Death Cross.', 'View Monte Carlo probabilistic forecast cones (68% / 95% CI), compute net ex-dividend opening prices (10% WHT) and scan Golden/Death Cross signals.'],
    ['4. Analyse Quantitative par Titre & Audit', '4. Single-Stock Quant Analysis & Audit', 'Explorez les courbes historiques avec Bandes de Bollinger (20,2), ratios de Sharpe et VaR, ticket flottant au toucher et Rapport d\u2019Audit certifi\u00e9 SHA-256.', 'Explore historical charts with Bollinger Bands (20,2), Sharpe and VaR ratios, touch crosshair tooltip and SHA-256 certified Audit Reports.'],
    ['5. Alertes & Suivi du March\u00e9 en Temps R\u00e9el', '5. Market Tracking & Custom Price Alerts', 'Suivez le carnet d\u2019ordres en direct (meilleur achat/vente, volumes) et programmez des alertes de franchissement de seuils modifiables \u00e0 tout moment.', 'Track the live order book (best bid/ask, volumes) and configure custom price-threshold alerts editable anytime.'],
    ['6. Compte Virtuel d\u2019Apprentissage', '6. Virtual Paper-Trading Account', 'Entra\u00eez-vous sans risque financier avec un capital virtuel : testez vos strat\u00e9gies d\u2019achat/vente et mesurez votre performance avant d\u2019investir en r\u00e9el.', 'Practice without financial risk using virtual capital: test buy/sell strategies and track performance before investing real funds.'],
    ['7. Portefeuille R\u00e9el & Ticket Courtier QR', '7. Real Portfolio & QR Broker Ticket', 'G\u00e9rez vos lignes r\u00e9elles (CTO/CEA), v\u00e9rifiez les frais r\u00e9glementaires par bourse et g\u00e9n\u00e9rez un ticket courtier scell\u00e9 SHA-256 avec QR Code ISO/IEC 18004.', 'Manage real holdings (CTO/CEA), check exchange-specific fees and generate a SHA-256 sealed broker ticket with an ISO/IEC 18004 QR Code.'],
    ['8. Simulateur Fiscal CEA (Loi 96-112)', '8. CEA Tax Simulator (Law 96-112)', 'Optimisez votre d\u00e9duction fiscale jusqu\u2019\u00e0 100 000 TND/an gr\u00e2ce \u00e0 la r\u00e9partition r\u00e9glementaire 80 % actions cot\u00e9es / 20 % BTA.', 'Optimize your annual tax deduction up to 100,000 TND/year with the statutory 80% listed equities / 20% sovereign bonds allocation.'],
    ['9. S\u00e9curit\u00e9 Locale (Code PIN & Face ID)', '9. Local Security (PIN & Face ID)', 'Activez dans Mon Compte un code PIN \u00e0 4 chiffres hach\u00e9 SHA-256 et la biom\u00e9trie (Face ID / Empreinte) pour verrouiller l\u2019acc\u00e8s \u00e0 vos portefeuilles.', 'Enable a SHA-256 hashed 4-digit PIN and biometrics (Face ID / Fingerprint) in My Account to lock access to your portfolios.'],
    ['10. Dictionnaire Bourse & Quant', '10. Quant & Markets Dictionary', 'Acc\u00e9dez depuis le menu lat\u00e9ral au glossaire bilingue FR/EN couvrant les r\u00e8gles CMF, CMA, SCA et les indicateurs quantitatifs.', 'Open the bilingual FR/EN glossary from the side drawer covering CMF, CMA, SCA regulations and quantitative indicators.'],
  ];

  @override
  Widget build(BuildContext context) {
    final isEn = ApiClient.selectedLang == 'en';
    final flt = _chapters.where((c) => _q.isEmpty || (isEn ? '${c[1]} ${c[3]}' : '${c[0]} ${c[2]}').toLowerCase().contains(_q)).toList();
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A192F), foregroundColor: Colors.white,
        title: Text(isEn ? 'Interactive User Manual' : 'Manuel Utilisateur Interactif', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        actions: [TextButton(onPressed: () async { await ApiClient.setLang(isEn ? 'fr' : 'en'); setState(() {}); }, child: Text(isEn ? 'FR' : 'EN', style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold)))],
      ),
      body: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(14, 12, 14, 6), child: TextField(
          onChanged: (v) => setState(() => _q = v.trim().toLowerCase()),
          decoration: InputDecoration(prefixIcon: const Icon(Icons.search, color: Color(0xFF0A192F)), hintText: isEn ? 'Search a module (CEA, QR, PIN, IA)...' : 'Rechercher un module (CEA, QR, PIN, IA)...', filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFCBD5E1)))),
        )),
        Expanded(child: ListView.builder(
          padding: const EdgeInsets.all(14), itemCount: flt.length,
          itemBuilder: (_, i) => Container(
            margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE2E8F0))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(isEn ? flt[i][1] : flt[i][0], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0A192F))),
              const SizedBox(height: 6),
              Text(isEn ? flt[i][3] : flt[i][2], style: const TextStyle(fontSize: 12.5, height: 1.4, color: Color(0xFF334155))),
            ]),
          ),
        )),
      ]),
    );
  }
}

class LiveOrderbookScreen extends StatefulWidget {
  const LiveOrderbookScreen({super.key});
  @override State<LiveOrderbookScreen> createState() => _LiveOrderbookScreenState();
}

class _LiveOrderbookScreenState extends State<LiveOrderbookScreen> {
  List<dynamic> _items = []; String _q = ''; double _spreadThr = 1.80; Timer? _tm;
  @override void initState() { super.initState(); _load(); _tm = Timer.periodic(const Duration(seconds: 12), (_) => _load()); }
  @override void dispose() { _tm?.cancel(); super.dispose(); }
  Future<void> _load() async { try { final r = await ApiClient.getOrderbook(); if (mounted) setState(() { _items = (r['items'] as List?) ?? []; if (r['spread_threshold_pct'] is num) _spreadThr = (r['spread_threshold_pct'] as num).toDouble(); }); } catch (_) {} }
  Map<String, dynamic>? _fg;
  Widget _buildMarketFearRadar() {
    int wideSpreads = 0;
    for (final raw in _items) {
      final a = raw as Map; final bid = numD(a['marketBidPrice']), ask = numD(a['marketAskPrice']);
      if (bid > 0 && ask > 0 && ((ask - bid) / bid) * 100 > _spreadThr) wideSpreads++;
    }
    final score = (_fg?['score'] is num) ? (_fg!['score'] as num).round() : 52;
    final lbl = (_fg?['label'] ?? 'Neutre').toString();
    final dt = (_fg?['date'] ?? '').toString();
    final det = (_fg?['details'] is Map) ? Map<String, dynamic>.from(_fg!['details']) : <String, dynamic>{};
    final Color tone = score < 30 ? const Color(0xFFD97706) : (score <= 55 ? const Color(0xFF38BDF8) : const Color(0xFF10B981));
    return Container(
      margin: const EdgeInsets.fromLTRB(10, 0, 10, 8), padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(color: const Color(0xFF112240), borderRadius: BorderRadius.circular(12), border: Border.all(color: tone.withValues(alpha: 0.55), width: 1.1)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.analytics_outlined, color: kGold, size: 17), const SizedBox(width: 6),
          Expanded(child: Text('Indice de Peur & Avidit\u00e9 ${ApiClient.selectedExchange}${dt.isNotEmpty ? ' ($dt)' : ''}', style: const TextStyle(color: const Color(0xFFFFD4AF37), fontSize: 11.5, fontWeight: FontWeight.bold))),
          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: tone.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(8), border: Border.all(color: tone)), child: Text('$score/100 \u2022 $lbl', style: TextStyle(color: tone, fontSize: 10.5, fontWeight: FontWeight.bold))),
        ]),
        const SizedBox(height: 6),
        ClipRRect(borderRadius: BorderRadius.circular(4), child: LinearProgressIndicator(value: score.clamp(0, 100) / 100.0, minHeight: 5, backgroundColor: Colors.white12, color: tone)),
        if (det.isNotEmpty) ...[
          const SizedBox(height: 7),
          ...det.entries.map((e) {
            final v = (e.value is num) ? (e.value as num).toDouble() : 50.0;
            return Padding(padding: const EdgeInsets.only(bottom: 3), child: Row(children: [
              Expanded(flex: 5, child: Text(e.key, style: const TextStyle(color: Colors.white70, fontSize: 9.8), overflow: TextOverflow.ellipsis)),
              Expanded(flex: 4, child: ClipRRect(borderRadius: BorderRadius.circular(3), child: LinearProgressIndicator(value: v.clamp(0, 100) / 100.0, minHeight: 4, backgroundColor: Colors.white12, color: const Color(0xFF60A5FA)))),
              const SizedBox(width: 6),
              SizedBox(width: 44, child: Text('${v.toStringAsFixed(1)}/100', textAlign: TextAlign.right, style: const TextStyle(color: const Color(0xFFFFD4AF37), fontSize: 9.5, fontWeight: FontWeight.w600))),
            ]));
          }),
        ],
        const SizedBox(height: 4),
        Text('Observation carnet : $wideSpreads valeur(s) avec \u00e9cart Achat/Vente > ${_spreadThr.toStringAsFixed(2)}% \u2014 Privil\u00e9giez un ordre \u00e0 cours limit\u00e9 sur les carnets peu profonds.', style: const TextStyle(color: Colors.white60, fontSize: 9.5)),
      ]),
    );
  }

  @override Widget build(BuildContext context) {
    final flt = _items.where((e) => _q.isEmpty || (e['marketMnemo'] ?? '').toString().toUpperCase().contains(_q)).toList();
    return Scaffold(backgroundColor: const Color(0xFF0A192F), appBar: AppBar(backgroundColor: const Color(0xFF0A192F), foregroundColor: const Color(0xFFD4AF37), title: Text('Carnet d\u2019Ordres Temps R\u00e9el ${ApiClient.selectedExchange}'), actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: _load)]), body: Column(children: [
      Padding(padding: const EdgeInsets.all(10), child: TextField(style: const TextStyle(color: Colors.white), decoration: InputDecoration(hintText: 'Filtrer valeur (${ApiClient.selectedExchange})...', hintStyle: const TextStyle(color: Colors.white54), prefixIcon: const Icon(Icons.search, color: Color(0xFF0A192F)), filled: true, fillColor: const Color(0xFF0A192F), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))), onChanged: (v) => setState(() => _q = v.trim().toUpperCase()))),
        if (_items.isNotEmpty) _buildMarketFearRadar(),
        Expanded(child: ListView.builder(itemCount: flt.length, itemBuilder: (_, i) { final a = flt[i]; final v = numD(a['marketVarPrevClose']); final tk = '${a['marketMnemo'] ?? ''}'; return Padding(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), child: Material(color: const Color(0xFF0A192F), borderRadius: BorderRadius.circular(10), child: InkWell(borderRadius: BorderRadius.circular(10), splashColor: const Color(0xFFD4AF37).withOpacity(0.25), onTap: () async { Map<String, dynamic> acc = {'id': 0, 'account_name': 'Compte Principal ${ApiClient.selectedExchange}', 'cash_dt': 100000.0}; try { final r = await ApiClient.getAny('/real-portfolio/accounts'); if (r is List && r.isNotEmpty) acc = Map<String, dynamic>.from(r.first as Map); } catch (_) {} if (!context.mounted) return; Navigator.push(context, MaterialPageRoute(builder: (_) => OrdersScreen(acc: acc, titres: const [], onRefresh: () async {}, initialTicker: tk))); }, child: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFD4AF37).withOpacity(0.35))), child: Row(children: [Expanded(flex: 2, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(tk, style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold, fontSize: 15)), Text('Qté: ${a['marketQuantity'] ?? 0} • Ordres: ${a['marketTradeCount'] ?? 0}', style: const TextStyle(color: Colors.white70, fontSize: 11))])), Expanded(child: Text('Achat: ${a['marketBidPrice'] ?? '-'}', style: const TextStyle(color: Color(0xFF10B981), fontSize: 12))), Expanded(child: Text('Vente: ${a['marketAskPrice'] ?? '-'}', style: const TextStyle(color: Color(0xFFEF4444), fontSize: 12))), Column(crossAxisAlignment: CrossAxisAlignment.end, children: [Text('${a['marketLastTradePrice'] ?? a['marketReferencePrice'] ?? '-'}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), Text('${v >= 0 ? '+' : ''}${v.toStringAsFixed(2)}%', style: TextStyle(color: v > 0 ? const Color(0xFF10B981) : (v < 0 ? const Color(0xFFEF4444) : Colors.white70), fontSize: 11)) ]), const SizedBox(width: 6), const Icon(Icons.chevron_right, color: Color(0xFFD4AF37), size: 18)]))))); })),
    ]));
  }
}

class BottomForumRequestBar extends StatelessWidget {
  const BottomForumRequestBar({super.key});
  static Widget actionRow(BuildContext ctx, String prefill) => Wrap(spacing: 8, runSpacing: 6, children: [
    ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4AF37), foregroundColor: const Color(0xFF0A192F), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6)), icon: const Icon(Icons.support_agent, size: 15), label: const Text('Conseiller Privé (Ticket)', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold)), onPressed: () => openAdvisorTicket(ctx, prefill: prefill)),
    OutlinedButton.icon(style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFF25D366), side: const BorderSide(color: Color(0xFF25D366)), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6)), icon: const Icon(Icons.groups, size: 15), label: const Text('Groupe WhatsApp', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)), onPressed: () { Clipboard.setData(const ClipboardData(text: BtaqAiResponder.whatsappGroupUrl)); ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(duration: Duration(seconds: 6), content: Text('Lien Groupe WhatsApp copié : ${BtaqAiResponder.whatsappGroupUrl}\nCollez-le dans votre navigateur/WhatsApp pour rejoindre la communauté.'))); }),
  ]);
  static void openAdvisorTicket(BuildContext ctx, {String prefill = ''}) {
    final nom = TextEditingController(), tel = TextEditingController(), mail = TextEditingController(), obj = TextEditingController(text: prefill);
    showModalBottomSheet(context: ctx, isScrollControlled: true, builder: (c) => Padding(padding: EdgeInsets.only(left: 16, right: 16, top: 16, bottom: MediaQuery.of(c).viewInsets.bottom + 16), child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Text('Contacter un Conseiller Privé βTAQ.AI', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15.5, color: Color(0xFF0A192F))),
      const SizedBox(height: 8), TextField(controller: nom, decoration: const InputDecoration(labelText: 'Nom & Prénom', border: OutlineInputBorder())),
      const SizedBox(height: 8), TextField(controller: tel, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Téléphone / WhatsApp', border: OutlineInputBorder())),
      const SizedBox(height: 8), TextField(controller: mail, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder())),
      const SizedBox(height: 8), TextField(controller: obj, maxLines: 2, decoration: const InputDecoration(labelText: 'Votre besoin (Abonnement, CEA, Épargne...)', border: OutlineInputBorder())),
      const SizedBox(height: 10), SizedBox(width: double.infinity, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0A192F), foregroundColor: const Color(0xFFD4AF37)), onPressed: () async { await ApiClient.submitRequest({'category': 'Conseiller Privé', 'subject': 'Ticket Conseiller - ${nom.text.trim()}', 'details': 'Tel: ${tel.text.trim()} | Email: ${mail.text.trim()} | Besoin: ${obj.text.trim()}'}); if (c.mounted) { Navigator.pop(c); ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('Ticket Conseiller Privé envoyé ! Un conseiller vous contactera rapidement.'))); } }, child: const Text('Envoyer mon Ticket Conseiller'))),
    ])));
  }
  void _openRequest(BuildContext ctx) {
    final subj = TextEditingController(), det = TextEditingController();
    String cat = 'Suggestion';
    String? aiAns; bool busy = false; showModalBottomSheet(context: ctx, isScrollControlled: true, builder: (c) => StatefulBuilder(builder: (c, setM) => Padding(padding: EdgeInsets.only(left: 16, right: 16, top: 16, bottom: MediaQuery.of(c).viewInsets.bottom + 16), child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Text('Envoyer une Request / Demande Support', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      const SizedBox(height: 8),
      DropdownButtonFormField<String>(value: cat, items: ['Suggestion', 'Assistance Technique', 'Demande Analyse Valeur', 'Autre'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) { if (v != null) cat = v; }),
      const SizedBox(height: 8),
      TextField(controller: subj, decoration: const InputDecoration(labelText: 'Sujet', border: OutlineInputBorder())),
      const SizedBox(height: 8),
      TextField(controller: det, maxLines: 3, decoration: const InputDecoration(labelText: 'D\u00e9tails de votre demande', border: OutlineInputBorder())),
      const SizedBox(height: 10),
      if (aiAns != null) Container(margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: const Color(0xFF0A192F), borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFD4AF37))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(aiAns!, style: const TextStyle(color: Colors.white, fontSize: 12.5, height: 1.4)), const SizedBox(height: 8), BottomForumRequestBar.actionRow(c, subj.text.trim())])), SizedBox(width: double.infinity, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0A192F), foregroundColor: const Color(0xFFD4AF37)), onPressed: busy ? null : () async { if (aiAns != null) { Navigator.pop(c); return; } setM(() => busy = true); try { await ApiClient.submitRequest({'category': cat, 'subject': subj.text.trim(), 'details': det.text.trim()}); } catch (_) {} final rep = await BtaqAiResponder.reply(category: cat, question: '${subj.text.trim()} : ${det.text.trim()}', isForum: false); if (c.mounted) setM(() { busy = false; aiAns = rep; }); }, child: Text(busy ? 'Analyse Agent IA...' : (aiAns != null ? 'Fermer' : 'Envoyer la Request')))),
    ]))));
  }
  @override Widget build(BuildContext context) {
    return Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: const Color(0xFF0A192F), border: Border(top: BorderSide(color: const Color(0xFFD4AF37).withOpacity(0.5)))), child: Row(children: [
      Expanded(child: OutlinedButton.icon(style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFFD4AF37), side: const BorderSide(color: Color(0xFFD4AF37))), icon: const Icon(Icons.forum, size: 16), label: const Text('Forum Traders', style: TextStyle(fontSize: 12)), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ForumTradersScreen())))),
      const SizedBox(width: 8),
      Expanded(child: ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4AF37), foregroundColor: const Color(0xFF0A192F)), icon: const Icon(Icons.support_agent, size: 16), label: const Text('Request', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)), onPressed: () => _openRequest(context))),
    ]));
  }
}


