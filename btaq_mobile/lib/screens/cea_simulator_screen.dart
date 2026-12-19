import 'package:flutter/material.dart';
import '../services/api_client.dart';
import '../widgets/pro_widgets.dart';

class CeaSimulatorScreen extends StatefulWidget {
  const CeaSimulatorScreen({super.key});
  @override State<CeaSimulatorScreen> createState() => _CeaSimulatorScreenState();
}

class _CeaSimulatorScreenState extends State<CeaSimulatorScreen> {
  String _profil = 'Salarie', _per = 'Mensuel', _mode = 'direct';
  final _rev = TextEditingController(text: '3500'), _vers = TextEditingController(text: '10000'), _cible = TextEditingController(text: '0');
  final _m1 = TextEditingController(text: '5000'), _m2 = TextEditingController(text: '5000'), _m3 = TextEditingController(text: '5000');
  bool _chef = true, _busy = false;
  int _par = 0;
  final List<bool> _hasE = [true, false, false, false];
  final List<String> _typE = ['ord', 'ord', 'ord', 'ord'];
  Map<String, dynamic>? _r;

  @override void initState() { super.initState(); _run(); }

  Future<void> _run({bool useOpt = false}) async {
    setState(() => _busy = true);
    int ord = 0, etud = 0, inf = 0;
    for (int i = 0; i < 4; i++) {
      if (!_hasE[i]) continue;
      if (_typE[i] == 'etud') etud++; else if (_typE[i] == 'inf') inf++; else ord++;
    }
    double vSend = double.tryParse(_vers.text) ?? 10000;
    if (_mode == 'plan') vSend = (double.tryParse(_m1.text) ?? 0) + (double.tryParse(_m2.text) ?? 0) + (double.tryParse(_m3.text) ?? 0);
    try {
      final res = await ApiClient.postAny('/cea/simulate', {
        'profil': _profil, 'periodicite': _per, 'revenu_brut': double.tryParse(_rev.text) ?? 3500,
        'chef_famille': _chef, 'nb_enfants': ord, 'nb_etudiants_non_boursiers': etud, 'nb_enfants_infirmes': inf, 'nb_parents': _par,
        'mode': useOpt ? 'inverse' : _mode, 'cible_gain': double.tryParse(_cible.text) ?? 0, 'versement_cea': vSend,
      });
      if (mounted && res is Map) {
        setState(() {
          _r = Map<String, dynamic>.from(res);
          if (useOpt || _mode == 'inverse') _vers.text = '${(_r!['versement_retenu'] ?? _r!['versement_optimal'] ?? 0).round()}';
        });
      }
    } catch (_) {}
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final eco = numD(_r?['economie_impot']), ecoM = numD(_r?['economie_mensuelle']);
    final ir0 = numD(_r?['irpp_sans_cea']), ir1 = numD(_r?['irpp_final_cea']);
    return ListView(padding: const EdgeInsets.all(14), children: [
      proBanner('Simulateur Fiscal CEA (LF 2026)', 'Bar\u00e8me IRPP Tunisie \u2022 Plafond 100 000 DT/an \u2022 Imp\u00f4t min. 45 %'),
      proCard(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        DropdownButtonFormField<String>(value: _profil, isExpanded: true, decoration: const InputDecoration(labelText: '1. Statut fiscal'), items: const [
          DropdownMenuItem(value: 'Salarie', child: Text('Salari\u00e9 (CNSS + Frais 10 %)')),
          DropdownMenuItem(value: 'BNC', child: Text('Profession Lib\u00e9rale / BNC')),
          DropdownMenuItem(value: 'Retraite', child: Text('Retrait\u00e9 / Pensionn\u00e9 (Abatt. 25 %)')),
        ], onChanged: (v) => setState(() => _profil = v ?? 'Salarie')),
        if (_profil == 'Salarie') DropdownButtonFormField<String>(value: _per, decoration: const InputDecoration(labelText: 'P\u00e9riodicit\u00e9'), items: const [DropdownMenuItem(value: 'Mensuel', child: Text('Mensuel (DT / mois)')), DropdownMenuItem(value: 'Annuel', child: Text('Annuel (DT / an)'))], onChanged: (v) => setState(() => _per = v ?? 'Mensuel')),
        TextField(controller: _rev, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: _profil == 'Salarie' ? 'Salaire brut (${_per == 'Mensuel' ? 'DT/mois' : 'DT/an'})' : (_profil == 'Retraite' ? 'Pension brute annuelle (DT)' : 'Revenu net annuel (DT)'))),
        CheckboxListTile(contentPadding: EdgeInsets.zero, title: const Text('Mari\u00e9(e) / Chef de famille (+300 DT)', style: TextStyle(fontSize: 12.5)), value: _chef, onChanged: (v) => setState(() => _chef = v ?? true)),
        const Text('Enfants \u00e0 charge (1er au 4e enfant) :', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: kNavy)),
        ...List.generate(4, (i) => Row(children: [
          SizedBox(width: 112, child: CheckboxListTile(dense: true, contentPadding: EdgeInsets.zero, title: Text('${i + 1}${i == 0 ? 'er' : 'e'} enf.', style: const TextStyle(fontSize: 11.5)), value: _hasE[i], onChanged: (v) => setState(() => _hasE[i] = v ?? false))),
          Expanded(child: DropdownButtonFormField<String>(value: _typE[i], isExpanded: true, decoration: const InputDecoration(isDense: true), items: const [
            DropdownMenuItem(value: 'ord', child: Text('Ordinaire (100 DT)', style: TextStyle(fontSize: 11.5))),
            DropdownMenuItem(value: 'etud', child: Text('\u00c9tudiant non boursier (1 000 DT)', style: TextStyle(fontSize: 11.5))),
            DropdownMenuItem(value: 'inf', child: Text('Enfant infirme (2 000 DT)', style: TextStyle(fontSize: 11.5))),
          ], onChanged: _hasE[i] ? (v) => setState(() => _typE[i] = v ?? 'ord') : null)),
        ])),
        DropdownButtonFormField<int>(value: _par, decoration: const InputDecoration(labelText: 'Parents \u00e0 charge (450 DT/parent, max 5 % rev.)'), items: [0, 1, 2].map((e) => DropdownMenuItem(value: e, child: Text('$e parent(s)'))).toList(), onChanged: (v) => setState(() => _par = v ?? 0)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(value: _mode, isExpanded: true, decoration: const InputDecoration(labelText: '2. Mode de calcul CEA'), items: const [
          DropdownMenuItem(value: 'direct', child: Text('Direct (Montant vers\u00e9 \u2192 Gain IRPP)')),
          DropdownMenuItem(value: 'inverse', child: Text('Inverse (Optimum / Cible IRPP)')),
          DropdownMenuItem(value: 'plan', child: Text('Plan 3 Versements programm\u00e9s')),
        ], onChanged: (v) => setState(() => _mode = v ?? 'direct')),
        if (_mode == 'direct') Row(children: [
          Expanded(child: TextField(controller: _vers, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Montant CEA (DT, max 100 000)'))),
          const SizedBox(width: 8),
          ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4AF37), foregroundColor: kNavy), onPressed: _busy ? null : () => _run(useOpt: true), child: const Text('\ud83c\udfaf Optimum', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
        ]),
        if (_mode == 'inverse') TextField(controller: _cible, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Gain fiscal cibl\u00e9 (DT) \u2014 0 = Optimum l\u00e9gal')),
        if (_mode == 'plan') Row(children: [
          Expanded(child: TextField(controller: _m1, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Vers. 1'))),
          const SizedBox(width: 6),
          Expanded(child: TextField(controller: _m2, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Vers. 2'))),
          const SizedBox(width: 6),
          Expanded(child: TextField(controller: _m3, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Vers. 3'))),
        ]),
        const SizedBox(height: 10),
        SizedBox(width: double.infinity, child: ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: kNavy, foregroundColor: Colors.white), onPressed: _busy ? null : () => _run(), icon: const Icon(Icons.calculate), label: Text(_busy ? 'Calcul...' : 'Calculer l\u2019\u00e9conomie IRPP CEA'))),
      ])),
      if (_r != null) ...[
        proSectionHeader(Icons.savings, 'R\u00e9sultat Fiscal Loi de Finances 2026'),
        Row(children: [
          proKpiCard('\u00c9conomie IRPP', '${fmtDt(eco)} DT', '+${_r!['rendement_fiscal_pct']}% \u2022 ${fmtDt(ecoM)} DT/mois', badgeColor: Colors.teal),
          const SizedBox(width: 8),
          proKpiCard('IRPP Avec CEA', '${fmtDt(ir1)} DT', 'Sans CEA: ${fmtDt(ir0)} DT', badgeColor: kNavy),
        ]),
        const SizedBox(height: 8),
        proCard(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Assiette imposable : ${fmtDt(_r!['assiette_initiale'] ?? 0)} DT (CNSS: ${fmtDt(_r!['cnss'] ?? 0)} \u2022 Abatt.: ${fmtDt(_r!['frais_pro'] ?? 0)} \u2022 Famille: ${fmtDt(_r!['ded_fam'] ?? 0)})', style: const TextStyle(fontSize: 11.5)),
          const SizedBox(height: 4),
          Text('Versement retenu : ${fmtDt(_r!['versement_retenu'] ?? 0)} DT \u2022 Optimum : ${fmtDt(_r!['versement_optimal'] ?? 0)} DT \u2022 Gain max : ${fmtDt(_r!['gain_max'] ?? 0)} DT', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: kNavy)),
          if (_r!['plancher_atteint'] == true) const Padding(padding: EdgeInsets.only(top: 4), child: Text('Plancher minimum d\u2019imp\u00f4t l\u00e9gal (45 %) atteint.', style: TextStyle(fontSize: 11, color: Colors.orange))),
          const Divider(height: 16),
          const Text('\u2696\ufe0f Cadre Juridique CEA : Code IRPP/IS art. 39 (plafond 100 000 DT/an, blocage 5 ans, \u226580 % actions cot\u00e9es BVMT / FCP CEA). D\u00e9cret n\u00b099-2773 & Arr\u00eat\u00e9 du 31/08/2002 (d\u00e9blocage anticip\u00e9 pour \u00e9v\u00e9nements impr\u00e9visibles).', style: TextStyle(fontSize: 11, color: Colors.black54)),
        ])),
      ],
    ]);
  }
}